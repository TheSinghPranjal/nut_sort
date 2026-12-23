import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/audio/audio_manager.dart';
import 'package:nut_sort/core/constants/game_constants.dart';
import 'package:nut_sort/core/services/ad_policy.dart';
import 'package:nut_sort/core/services/key_value_store.dart';
import 'package:nut_sort/core/services/save_game_manager.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/board_event.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_session.dart';
import 'package:nut_sort/features/island/domain/island.dart';
import 'package:nut_sort/features/island/presentation/providers/island_providers.dart';
import 'package:nut_sort/features/levels/presentation/providers/level_providers.dart';
import 'package:nut_sort/features/powerups/domain/power_up.dart';
import 'package:nut_sort/features/powerups/presentation/providers/power_up_providers.dart';
import 'package:nut_sort/features/rewards/domain/reward_policy.dart';
import 'package:nut_sort/features/rewards/presentation/providers/reward_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../helpers/boards.dart' show colors;
import '../helpers/test_app.dart';

/// A headless player: drives GameController and reports landings itself.
class Player {
  Player(this.container, this.levelId) {
    container.listen(gameControllerProvider(levelId), (_, _) {});
    game.open();
  }

  final ProviderContainer container;
  final int levelId;

  GameController get game =>
      container.read(gameControllerProvider(levelId).notifier);
  GameSession get session => container.read(gameControllerProvider(levelId));

  void move(int from, int to) {
    game
      ..tapBolt(from)
      ..tapBolt(to);
    land();
  }

  void land() =>
      session.events.whereType<NutMovedEvent>().forEach(game.onNutLanded);

  void solve() {
    for (final m in session.level.solution) {
      move(m.sourceBoltId, m.destinationBoltId);
    }
  }
}

void unlockAll(MemoryKeyValueStore store) => store.data['progress'] =
    '{"v":1,"data":{"unlocked":100,"last":1,"stars":{},"best":{}}}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('winning saves stars, pays once and unlocks the next level', () async {
    final c = await testContainer();
    final p = Player(c, 1)..solve();
    expect(p.session.puzzle.isCompleted, isTrue);
    expect(p.session.resultReady, isTrue);
    expect(p.session.result!.stars, 3);
    expect(p.session.result!.reward.isEmpty, isFalse);
    expect(c.read(progressProvider).unlockedLevel, 2);
    final coins = c.read(walletProvider).coins;
    expect(coins, greaterThan(GameConstants.startingCoins));

    p.game.replay();
    p.solve();
    expect(p.session.result!.reward, LevelReward.none);
    expect(c.read(walletProvider).coins, coins);
  });

  test('the campaign can be played to level 2000 without purchases', () async {
    // levels_test replays every solution; here a sample goes through the game.
    final c = await testContainer();
    var played = 0;
    for (var id = 1; id <= 2000; id++) {
      expect(c.read(progressProvider).isUnlocked(id), isTrue);
      expect(c.read(progressProvider).isUnlocked(id + 1), isFalse);
      if (id <= 100 || id % 50 == 0) {
        final p = Player(c, id)..solve();
        expect(p.session.puzzle.isCompleted, isTrue, reason: 'level $id');
        played++;
        await c.pump(); // releases the finished game, like leaving the screen
      } else {
        c.read(progressProvider.notifier).completeLevel(id, stars: 3, moves: 1);
      }
    }
    expect(c.read(progressProvider).completedCount, 2000);
    expect(c.read(progressProvider).totalStars, 6000);
    expect(c.read(walletProvider).rewardedLevels.length, played);
  });

  test('finishing the old last level opens the levels added later', () async {
    final store = MemoryKeyValueStore()
      ..data['progress'] =
          '{"v":1,"data":{"unlocked":100,"last":100,"stars":{"100":2},"best":{"100":80}}}';
    final progress = (await testContainer(store: store)).read(progressProvider);
    expect(progress.unlockedLevel, 101);
    expect(progress.lastPlayedLevel, 101);
    expect(progress.starsOf(100), 2);

    final waiting = MemoryKeyValueStore();
    unlockAll(waiting); // level 100 open but not finished yet
    final c = await testContainer(store: waiting);
    expect(c.read(progressProvider).unlockedLevel, 100);
  });

  test('an unfinished board comes back after the app is killed', () async {
    final store = MemoryKeyValueStore();
    unlockAll(store);
    final first = Player(await testContainer(store: store), 66);
    for (final m in first.session.level.solution.take(6)) {
      first.move(m.sourceBoltId, m.destinationBoltId);
    }
    first.game.addBolt();
    first.game.undo();
    first.land();
    final before = first.session;

    final again = Player(await testContainer(store: store), 66);
    expect(again.session.puzzle.bolts, before.puzzle.bolts);
    expect(again.session.puzzle.moveCount, 5);
    expect(again.session.undosLeft, GameConstants.freeUndosPerAttempt - 1);
    expect(again.session.puzzle.undoHistory.length, 5);
    again.game.undo();
    expect(again.session.puzzle.moveCount, 4);
  });

  test('trying another level keeps the first game in progress', () async {
    final store = MemoryKeyValueStore();
    unlockAll(store);
    final c = await testContainer(store: store);
    final p = Player(c, 40);
    final m = p.session.level.solution.first;
    p.move(m.sourceBoltId, m.destinationBoltId);
    Player(c, 41).solve();
    final again = Player(await testContainer(store: store), 40);
    expect(again.session.puzzle.moveCount, 1);
  });

  test('a save made on different level data is ignored', () async {
    final store = MemoryKeyValueStore();
    final p = Player(await testContainer(store: store), 1);
    p.move(1, 2);
    expect(p.session.puzzle.moveCount, 1);
    store.data['session'] = store.data['session']!.replaceFirst(
      RegExp('"signature":"[^"]+"'),
      '"signature":"old"',
    );
    final again = Player(await testContainer(store: store), 1);
    expect(again.session.puzzle.moveCount, 0);
  });

  test('a group flies nut by nut and wins once the last one lands', () async {
    final c = await testContainer();
    final p = Player(c, 3);
    NutMovedEvent last() => p.session.events.whereType<NutMovedEvent>().last;
    final m = p.session.level.solution.first;
    p.game
      ..tapBolt(m.sourceBoltId)
      ..tapBolt(m.destinationBoltId);
    final group = p.session.events.whereType<NutMovedEvent>().toList();
    expect([for (final e in group) e.order], [0, 1]);
    expect([for (final e in group) e.toSlot], [0, 1]);
    expect(p.session.puzzle.moveCount, 1);
    p.land();

    expect(p.game.undo(), PowerUpOutcome.applied);
    expect(last().order, 1, reason: 'undo brings the whole group back');
    expect(p.session.puzzle.moveCount, 0);
    p.land();

    final solution = p.session.level.solution;
    for (final m in solution.take(solution.length - 1)) {
      p.move(m.sourceBoltId, m.destinationBoltId);
    }
    p.game
      ..tapBolt(solution.last.sourceBoltId)
      ..tapBolt(solution.last.destinationBoltId);
    expect(p.session.puzzle.isCompleted, isTrue);
    final finale = p.session.events.whereType<NutMovedEvent>().toList();
    final size = finale.last.order + 1;
    expect(size, greaterThan(1));
    final landing = finale.sublist(finale.length - size);
    landing.take(size - 1).forEach(p.game.onNutLanded);
    expect(p.session.resultReady, isFalse);
    p.game.onNutLanded(landing.last);
    expect(p.session.resultReady, isTrue);
  });

  test('a nut in the air cannot be picked up', () async {
    final c = await testContainer();
    final p = Player(c, 1);
    p.game
      ..tapBolt(1)
      ..tapBolt(2)
      ..tapBolt(2);
    expect(p.session.puzzle.selectedBoltId, isNull);
    expect(p.game.undo(), PowerUpOutcome.busy);
    p.land();
    p.game.tapBolt(2);
    expect(p.session.puzzle.selectedBoltId, 2);
  });

  test('invalid moves are reported and change nothing', () async {
    final audio = SilentAudioManager();
    final p = Player(await testContainer(audio: audio), 2);
    final before = colors(p.session.puzzle);
    // Level 2 starts with two full bolts, so this cannot be legal.
    p.game
      ..tapBolt(0)
      ..tapBolt(1);
    expect(colors(p.session.puzzle), before);
    expect(p.session.puzzle.moveCount, 0);
    expect(p.session.events.last, isA<InvalidMoveEvent>());
    expect(audio.played, contains(Sfx.invalid));
  });

  group('power-ups', () {
    test('undo runs out and can be topped up', () async {
      final p = Player(await testContainer(), 1);
      expect(p.game.undo(), PowerUpOutcome.nothingToUndo);
      for (var i = 0; i < GameConstants.freeUndosPerAttempt; i++) {
        p.move(1, 2);
        expect(p.game.undo(), PowerUpOutcome.applied);
        p.land();
      }
      p.move(1, 2);
      expect(p.game.undo(), PowerUpOutcome.needsMore);
      p.game.grantUndos(PowerUp.undo.pack);
      expect(p.game.undo(), PowerUpOutcome.applied);
    });

    test('add bolt is level-gated, limited and survives rapid taps', () async {
      final store = MemoryKeyValueStore();
      unlockAll(store);
      final c = await testContainer(store: store);
      expect(Player(c, 20).game.addBolt(), PowerUpOutcome.lockedUntilLevel);
      final p = Player(c, 25);
      final bolts = p.session.puzzle.bolts.length;
      expect(p.game.addBolt(), PowerUpOutcome.applied);
      expect(p.game.addBolt(), PowerUpOutcome.limitReached);
      expect(p.session.puzzle.bolts.length, bolts + 1);
      expect(
        c.read(powerUpProvider).extraBolts,
        GameConstants.startingExtraBolts - 1,
      );
    });

    test('hints follow a real solution and only charge when shown', () async {
      final c = await testContainer();
      final p = Player(c, 5);
      expect(await p.game.requestHint(), PowerUpOutcome.applied);
      expect(p.session.hintStatus, HintStatus.shown);
      expect(p.session.puzzle.moveCount, 0, reason: 'never moves by itself');
      expect(await p.game.requestHint(), PowerUpOutcome.busy);
      expect(c.read(powerUpProvider).hints, GameConstants.startingHints - 1);
      p.game.playHint();
      p.land();
      expect(p.session.puzzle.moveCount, 1);
      expect(p.session.hintStatus, HintStatus.none);
    });

    test('purchases need enough coins', () async {
      final c = await testContainer();
      final shop = c.read(powerUpProvider.notifier);
      expect(shop.pay(PowerUp.addBolt), isTrue);
      expect(shop.pay(PowerUp.addBolt), isFalse);
      expect(
        c.read(walletProvider).coins,
        GameConstants.startingCoins - PowerUp.addBolt.cost,
      );
    });
  });

  group('saves', () {
    test('old documents are migrated step by step', () {
      final store = MemoryKeyValueStore()
        ..data['wallet'] = jsonEncode({
          'v': 1,
          'data': {'money': 5},
        });
      final saves = SaveGameManager(
        store,
        migrations: {
          SaveDocument.wallet: [
            (d) => {'coins': d['money']},
            (d) => {...d, 'screws': 0},
          ],
        },
      );
      expect(saves.load(SaveDocument.wallet, (d) => d), {
        'coins': 5,
        'screws': 0,
      });
    });

    test('unreadable documents are backed up, not lost', () {
      final store = MemoryKeyValueStore()..data['wallet'] = 'not json';
      final saves = SaveGameManager(store);
      expect(saves.load(SaveDocument.wallet, (d) => d), isNull);
      expect(store.data['wallet.backup'], 'not json');
    });
  });

  test('the island needs levels and screws, and is affordable', () async {
    final c = await testContainer();
    final island = c.read(islandProvider.notifier);
    final first = IslandCatalog.items.first;
    expect(island.check(first), BuildCheck.needsLevels);
    expect(island.construct(first), isFalse);
    Player(c, 1).solve();
    expect(island.check(first), BuildCheck.needsScrews);
    Player(c, 2).solve();
    expect(island.construct(first), isTrue);
    expect(island.construct(first), isFalse, reason: 'only once');

    // Even one-star wins on every level pay for everything.
    final levels = c.read(levelManagerProvider).levels;
    final income = levels.fold(
      0,
      (sum, l) => sum + const RewardPolicy().firstClear(l, 1).screws,
    );
    final cost = IslandCatalog.items.fold(0, (sum, i) => sum + i.cost);
    expect(income, greaterThanOrEqualTo(cost));
  });

  test('interstitials are rare and never early', () {
    final policy = AdPolicy();
    final t = DateTime(2026);
    for (var i = 0; i < 4; i++) {
      policy.levelFinished();
    }
    expect(policy.shouldShow(finishedLevel: 9, now: t), isFalse);
    expect(policy.shouldShow(finishedLevel: 12, now: t), isTrue);
    policy.shown(t);
    for (var i = 0; i < 4; i++) {
      policy.levelFinished();
    }
    final soon = t.add(const Duration(minutes: 1));
    expect(policy.shouldShow(finishedLevel: 16, now: soon), isFalse);
    final later = t.add(const Duration(minutes: 4));
    expect(policy.shouldShow(finishedLevel: 16, now: later), isTrue);
  });
}
