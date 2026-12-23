import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/l10n/l10n.dart';
import 'package:nut_sort/core/services/key_value_store.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:nut_sort/features/levels/presentation/providers/level_providers.dart';
import 'package:nut_sort/features/rewards/presentation/providers/reward_providers.dart';
import 'package:nut_sort/features/settings/domain/game_settings.dart';
import 'package:nut_sort/features/settings/presentation/providers/settings_providers.dart';
import 'package:nut_sort/shared/widgets/bolt_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openFirstLevel(WidgetTester tester) =>
      tapAndSettle(tester, key('continue-button'));

  testWidgets('home shows progress, balance and the way into the game', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('COLOR PUZZLE'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('0 of 2000 completed'), findsOneWidget);
    expect(find.text('100'), findsOneWidget); // starting coins
    await openFirstLevel(tester);
    expect(boltFinder(0), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap to select, tap to move, tap again to put back', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await openFirstLevel(tester);
    final provider = gameControllerProvider(1);
    double lift() => tester
        .widget<BoltWidget>(
          find.descendant(of: boltFinder(1), matching: find.byType(BoltWidget)),
        )
        .lift;

    await tapAndSettle(tester, boltFinder(1));
    expect(c.read(provider).puzzle.selectedBoltId, 1);
    expect(lift(), 1);
    expect(find.text('Now tap this bolt to drop it'), findsOneWidget);
    await tapAndSettle(tester, boltFinder(1));
    expect(c.read(provider).puzzle.selectedBoltId, isNull);
    expect(lift(), 0);

    await tapAndSettle(tester, boltFinder(1));
    await tapAndSettle(tester, boltFinder(2));
    expect(c.read(provider).puzzle.moveCount, 1);
    expect(tester.widget<Text>(key('move-count')).data, '1');
    expect(lift(), 0, reason: 'the next nut must stay seated');
  });

  testWidgets('dragging a nut moves it; a bad drop returns it', (tester) async {
    final c = await pumpApp(tester);
    await openFirstLevel(tester);
    final provider = gameControllerProvider(1);
    final from = tester.getCenter(boltFinder(1));
    final to = tester.getCenter(boltFinder(2));

    await tester.dragFrom(from, const Offset(0, -260));
    await settle(tester);
    expect(c.read(provider).puzzle.moveCount, 0);
    expect(c.read(provider).puzzle.selectedBoltId, isNull);

    await tester.dragFrom(from, to - from);
    await settle(tester);
    expect(c.read(provider).puzzle.moveCount, 1);
    expect(c.read(provider).puzzle.boltById(2)!.nuts.length, 1);
  });

  testWidgets('winning shows the popup, pays, and leads to level 2', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await openFirstLevel(tester);
    final level = c.read(levelManagerProvider).level(1);
    for (final m in level.solution) {
      await tapAndSettle(tester, boltFinder(m.sourceBoltId));
      await tapAndSettle(tester, boltFinder(m.destinationBoltId));
    }
    await settle(tester, 2500);
    expect(key('victory-popup'), findsOneWidget);
    expect(c.read(walletProvider).coins, 135);
    await tapAndSettle(tester, key('next-level'));
    expect(find.text('Level 2'), findsOneWidget);
    expect(c.read(progressProvider).unlockedLevel, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a game in progress resumes after restarting the app', (
    tester,
  ) async {
    final store = MemoryKeyValueStore();
    await pumpApp(tester, store: store);
    await openFirstLevel(tester);
    await tapAndSettle(tester, boltFinder(1));
    await tapAndSettle(tester, boltFinder(2));
    await tester.pumpWidget(const SizedBox());

    final c = await pumpApp(tester, store: store);
    await openFirstLevel(tester);
    expect(c.read(gameControllerProvider(1)).puzzle.moveCount, 1);
    await tapAndSettle(tester, key('undo-button'));
    expect(c.read(gameControllerProvider(1)).puzzle.moveCount, 0);
  });

  testWidgets('restart asks first, then resets the board', (tester) async {
    final c = await pumpApp(tester);
    await openFirstLevel(tester);
    await tapAndSettle(tester, boltFinder(1));
    await tapAndSettle(tester, boltFinder(2));
    await tapAndSettle(tester, key('restart-button'));
    expect(find.text('Start this level again from the beginning?'), findsOne);
    await tapAndSettle(tester, find.text('Restart').last);
    expect(c.read(gameControllerProvider(1)).puzzle.moveCount, 0);
  });

  testWidgets('settings apply at once and persist', (tester) async {
    final c = await pumpApp(tester);
    await tapAndSettle(tester, key('settings-button'));
    for (final toggle in ['music', 'sound', 'haptics']) {
      await tapAndSettle(tester, key('toggle-$toggle'));
    }
    await tapAndSettle(tester, key('language'));
    await tapAndSettle(tester, key('language-de'));
    expect(find.text('Einstellungen'), findsOneWidget);
    expect(c.read(settingsProvider).musicEnabled, isFalse);
    await tester.pumpWidget(const SizedBox());

    final again = await pumpApp(tester);
    final s = again.read(settingsProvider);
    expect(
      [s.musicEnabled, s.soundEnabled, s.hapticsEnabled, s.languageCode],
      [false, false, false, 'de'],
    );
    expect(find.text('FARBPUZZLE'), findsOneWidget);
  });

  testWidgets('appearance switches instantly and persists', (tester) async {
    final c = await pumpApp(tester);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tapAndSettle(tester, key('settings-button'));
    await tapAndSettle(tester, key('appearance'));
    await tapAndSettle(tester, key('appearance-light'));
    expect(c.read(settingsProvider).appearance, Appearance.light);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    await tapAndSettle(tester, key('settings-button'));
    await tapAndSettle(tester, key('appearance'));
    await tapAndSettle(tester, key('appearance-system'));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    await tester.pumpWidget(const SizedBox());

    final again = await pumpApp(tester);
    expect(again.read(settingsProvider).appearance, Appearance.system);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });

  testWidgets('reset progress needs confirmation and clears everything', (
    tester,
  ) async {
    final store = MemoryKeyValueStore()
      ..data['progress'] =
          '{"v":1,"data":{"unlocked":9,"last":9,"stars":{"1":3},"best":{}}}';
    final c = await pumpApp(tester, store: store);
    await tapAndSettle(tester, key('settings-button'));
    await tapAndSettle(tester, key('reset-progress'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(c.read(progressProvider).unlockedLevel, 9);
    await tapAndSettle(tester, key('reset-progress'));
    await tapAndSettle(tester, find.text('Delete'));
    expect(c.read(progressProvider).unlockedLevel, 1);
    expect(store.data['progress'], isNull);
  });

  testWidgets('locked levels stay closed', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, key('levels-button'));
    await tapAndSettle(tester, key('level-2'));
    expect(find.text('Finish the previous level first'), findsOneWidget);
    expect(boltFinder(0), findsNothing);
    await settle(tester, 2600); // let the message disappear
  });

  testWidgets('no text overflows in any language on the smallest phone', (
    tester,
  ) async {
    for (final code in supportedLanguages.keys) {
      SharedPreferences.setMockInitialValues({'settings.language': code});
      await pumpApp(
        tester,
        size: const Size(320, 568),
        padding: EdgeInsets.zero,
      );
      await tapAndSettle(tester, key('settings-button'));
      expect(tester.takeException(), isNull, reason: code);
      await tester.tapAt(const Offset(4, 4));
      await settle(tester);
      await openFirstLevel(tester);
      expect(tester.takeException(), isNull, reason: code);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
