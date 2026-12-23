import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/constants/game_constants.dart';
import 'package:nut_sort/core/theme/app_colors.dart';
import 'package:nut_sort/features/gameplay/presentation/widgets/level_tip.dart';
import 'package:nut_sort/features/levels/data/asset_level_repository.dart';
import 'package:nut_sort/features/levels/domain/level_config.dart';
import 'package:nut_sort/features/levels/domain/level_generator.dart';
import 'package:nut_sort/features/levels/domain/level_manager.dart';
import 'package:nut_sort/features/levels/domain/level_verifier.dart';

void main() {
  late List<LevelConfig> levels;
  setUpAll(
    () async => levels = await const AssetLevelRepository().loadLevels(),
  );

  test('levels 1 to 2000 load in order', () {
    expect([for (final l in levels) l.id], [for (var i = 1; i <= 2000; i++) i]);
    expect(levels.length, GameConstants.totalLevels);
  });

  test('every level is well-formed and solvable', () {
    const verifier = LevelVerifier();
    for (final l in levels) {
      expect(verifier.verify(l).problems, isEmpty, reason: 'level ${l.id}');
    }
  });

  test('every colour fills one bolt exactly and can be painted', () {
    for (final l in levels) {
      final counts = <int, int>{};
      for (final n in l.bolts.expand((b) => b.nuts)) {
        counts[n.colorId] = (counts[n.colorId] ?? 0) + 1;
      }
      expect(counts.keys.every((c) => c < AppColors.nuts.length), isTrue);
      for (final count in counts.values) {
        expect([l.minCapacity, l.maxCapacity], contains(count));
      }
      expect(l.maxCapacity, lessThanOrEqualTo(6), reason: 'solver limit');
    }
  });

  test('no two levels are the same, even recoloured or reordered', () {
    final keys = {for (final l in levels) LevelGenerator.canonicalKey(l.bolts)};
    expect(keys.length, levels.length);
  });

  test('the duplicate check sees through recolouring and reordering', () {
    final l = levels[40];
    final disguised = LevelConfig.fromJson({
      ...l.toJson(),
      'bolts': [
        for (final b in (l.toJson()['bolts'] as List).reversed)
          <String, dynamic>{
            ...b as Map<String, dynamic>,
            'nuts': [for (final c in b['nuts'] as List) 7 - (c as int)],
          },
      ],
    });
    expect(
      LevelGenerator.canonicalKey(disguised.bolts),
      LevelGenerator.canonicalKey(l.bolts),
    );
  });

  test('bands follow the planned size and difficulty', () {
    // first, last, bolts, colours
    const plan = [
      (Difficulty.beginner, 1, 10, 3, 4, 2, 3),
      (Difficulty.easy, 11, 20, 4, 5, 3, 4),
      (Difficulty.medium, 21, 35, 5, 6, 4, 5),
      (Difficulty.intermediate, 36, 50, 6, 7, 5, 6),
      (Difficulty.advanced, 51, 65, 7, 8, 6, 7),
      (Difficulty.hard, 66, 80, 8, 9, 7, 8),
      (Difficulty.expert, 81, 100, 9, 11, 8, 9),
      (Difficulty.master, 101, 500, 9, 11, 7, 9),
      (Difficulty.legend, 501, 1000, 9, 11, 7, 9),
      (Difficulty.mythic, 1001, 1500, 10, 11, 8, 9),
      (Difficulty.immortal, 1501, 2000, 10, 11, 9, 9),
    ];
    var previous = 0.0;
    for (final (d, first, last, b0, b1, c0, c1) in plan) {
      final band = levels.sublist(first - 1, last);
      for (final l in band) {
        expect(l.difficulty, d);
        expect(l.boltCount, inInclusiveRange(b0, b1), reason: 'level ${l.id}');
        expect(l.colorCount, inInclusiveRange(c0, c1), reason: 'level ${l.id}');
        expect(l.emptyBoltCount, inInclusiveRange(1, 2));
      }
      final average = band.fold(0, (sum, l) => sum + l.parMoves) / band.length;
      expect(average, greaterThan(previous), reason: d.name);
      previous = average;
    }
  });

  test('each pack has more nuts and more hidden nuts than the one before', () {
    var nuts = 0.0, hidden = 0.0;
    for (final (first, last) in [
      (101, 500),
      (501, 1000),
      (1001, 1500),
      (1501, 2000),
    ]) {
      final pack = levels.sublist(first - 1, last);
      final all = pack.expand((l) => l.bolts).expand((b) => b.nuts);
      final averageNuts = all.length / pack.length;
      final averageHidden = all.where((n) => n.isMystery).length / pack.length;
      expect(averageNuts, greaterThan(nuts), reason: 'level $first');
      expect(averageHidden, greaterThan(hidden), reason: 'level $first');
      nuts = averageNuts;
      hidden = averageHidden;
      expect(
        pack.where((l) => l.emptyBoltCount == 1).length,
        pack.length ~/ 5,
        reason: 'tight boards from level $first',
      );
    }
  });

  test('mechanics appear first on the level that explains them', () {
    const intro = {
      LevelMechanic.lockedBolt: IntroLevels.lockedBolt,
      LevelMechanic.limitedMoves: IntroLevels.limitedMoves,
      LevelMechanic.tallBolts: IntroLevels.tallBolts,
      LevelMechanic.mystery: IntroLevels.mystery,
      LevelMechanic.frozenNuts: IntroLevels.frozenNuts,
      LevelMechanic.colorReveal: IntroLevels.colorReveal,
    };
    expect(intro.keys, unorderedEquals(LevelMechanic.values));
    for (final e in intro.entries) {
      final first = levels.firstWhere((l) => l.mechanics.contains(e.key));
      expect(first.id, e.value, reason: e.key.name);
    }
    expect(IntroLevels.extraBolt, GameConstants.extraBoltUnlockLevel);
  });

  test('levels survive a JSON round trip', () {
    for (final l in levels) {
      final copy = LevelConfig.fromJson(l.toJson());
      expect(copy.signature, l.signature);
      expect(copy.toJson().toString(), l.toJson().toString());
    }
  });

  test('stars depend on moves but any finish earns one', () {
    final manager = LevelManager(levels);
    final l = manager.level(50);
    expect(manager.starsFor(l, l.parMoves), 3);
    expect(manager.starsFor(l, (l.parMoves * 1.5).round()), 2);
    expect(manager.starsFor(l, 9999), 1);
    expect(manager.nextLevel(2000), isNull);
  });

  test('the generator is deterministic', () {
    const plan = LevelBlueprint(
      id: 1,
      difficulty: Difficulty.hard,
      colors: 7,
      emptyBolts: 2,
      mysteryRatio: .4,
    );
    LevelConfig make() {
      final g = LevelGenerator(5);
      while (true) {
        final l = g.tryGenerate(plan);
        if (l != null) return l;
      }
    }

    expect(make().toJson().toString(), make().toJson().toString());
  });
}
