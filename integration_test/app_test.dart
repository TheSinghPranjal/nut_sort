import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nut_sort/app/app.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:nut_sort/features/levels/presentation/providers/level_providers.dart';
import 'package:nut_sort/features/settings/presentation/providers/reset_progress.dart';
import 'package:nut_sort/main.dart' as app;

/// Plays the real app on a device, with real storage, audio and plugins:
///   flutter test integration_test -d DEVICE
///
/// This resets the game's saved progress on that device.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Finder key(String k) => find.byKey(ValueKey(k));

  // The scenery never stops moving, so pumpAndSettle would never return.
  Future<void> wait(WidgetTester tester, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await wait(tester, 100);
    }
    expect(finder, findsOneWidget);
    await wait(tester, 500);
  }

  Future<void> tap(WidgetTester tester, Finder finder, [int ms = 600]) async {
    await tester.tap(finder);
    await wait(tester, ms);
  }

  testWidgets('play, win, hint, undo and resume after a restart', (
    tester,
  ) async {
    // Services degrade silently for players, but must not do so in this test.
    final problems = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message?.contains('unavailable') ?? false) problems.add(message!);
      print(message, wrapWidth: wrapWidth);
    };
    addTearDown(() => debugPrint = print);

    await app.main();
    await waitFor(tester, key('continue-button'));
    var container = ProviderScope.containerOf(
      tester.element(find.byType(NutSortApp)),
    );
    // The element of a ConsumerWidget is its WidgetRef.
    await resetAllProgress(
      tester.element(find.byType(NutSortApp)) as WidgetRef,
    );
    await wait(tester, 300);

    await tap(tester, key('continue-button'), 1000);
    for (final m in container.read(levelManagerProvider).level(1).solution) {
      await tap(tester, key('bolt-${m.sourceBoltId}'));
      await tap(tester, key('bolt-${m.destinationBoltId}'));
    }
    await waitFor(tester, key('victory-popup'));
    await wait(tester, 1500);
    await tap(tester, key('next-level'), 1200);
    expect(find.text('Level 2'), findsOneWidget);

    // The hint is computed in a real isolate here.
    final game = gameControllerProvider(2);
    await tap(tester, key('hint-button'), 300);
    await waitFor(tester, key('play-hint'));
    await tap(tester, key('play-hint'), 900);
    expect(container.read(game).puzzle.moveCount, 1);
    await tap(tester, key('undo-button'), 900);
    expect(container.read(game).puzzle.moveCount, 0);

    final first = container.read(levelManagerProvider).level(2).solution.first;
    await tap(tester, key('bolt-${first.sourceBoltId}'));
    await tap(tester, key('bolt-${first.destinationBoltId}'), 900);
    expect(container.read(game).puzzle.moveCount, 1);

    // A cold start that reads everything back from disk.
    await tester.pumpWidget(const SizedBox());
    await wait(tester, 500);
    await app.main();
    await waitFor(tester, key('continue-button'));
    container = ProviderScope.containerOf(
      tester.element(find.byType(NutSortApp)),
    );
    expect(container.read(progressProvider).unlockedLevel, 2);
    await tap(tester, key('continue-button'), 1000);
    expect(container.read(game).puzzle.moveCount, 1);
    expect(tester.takeException(), isNull);
    debugPrint = print;
    expect(problems, isEmpty);
  });
}
