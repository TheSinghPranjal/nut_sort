import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/l10n/l10n.dart';
import 'package:nut_sort/core/services/ad_service.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:nut_sort/features/gameplay/presentation/screens/gameplay_screen.dart';
import 'package:nut_sort/features/powerups/presentation/providers/power_up_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

class _Ads extends NoAdService {
  bool earns = true;
  int shown = 0;

  @override
  Future<bool> showRewarded() async {
    shown++;
    return earns;
  }
}

Finder _in(String button, Finder matching) =>
    find.descendant(of: find.byKey(ValueKey(button)), matching: matching);
final _adBadge = find.byKey(const ValueKey('ad-badge'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(ProviderContainer, _Ads)> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    final ads = _Ads()..rewardedReady.value = true;
    final overrides = await tester.runAsync(testOverrides);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...overrides!, adServiceProvider.overrideWithValue(ads)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: Size(390, 844), disableAnimations: true),
            child: GameplayScreen(levelId: 1),
          ),
        ),
      ),
    );
    await settle(tester);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    return (
      ProviderScope.containerOf(tester.element(find.byType(GameplayScreen))),
      ads,
    );
  }

  testWidgets('empty undo stays enabled and an ad refills 5', (tester) async {
    final (c, ads) = await open(tester);
    final undo = find.byKey(const ValueKey('undo-button'));
    int left() => c.read(gameControllerProvider(1)).undosLeft;
    for (var i = 0; i < 5; i++) {
      await tapAndSettle(tester, boltFinder(1));
      await tapAndSettle(tester, boltFinder(2));
      await tapAndSettle(tester, undo);
    }
    expect(left(), 0);
    expect(c.read(gameControllerProvider(1)).canUndo, isFalse);
    expect(_in('undo-button', _adBadge), findsOneWidget);

    ads.earns = false;
    await tapAndSettle(tester, undo);
    expect((ads.shown, left()), (1, 0), reason: 'closed early: no reward');

    ads.earns = true;
    await tapAndSettle(tester, undo);
    expect((ads.shown, left()), (2, 5));
    expect(_in('undo-button', find.text('5')), findsOneWidget);
    expect(_in('undo-button', _adBadge), findsNothing);
  });

  testWidgets('an ad refills 3 hints; without one coins are offered', (
    tester,
  ) async {
    final (c, ads) = await open(tester);
    final hint = find.byKey(const ValueKey('hint-button'));
    final stock = c.read(powerUpProvider.notifier);
    while (stock.consumeHint()) {}
    await settle(tester);
    expect(_in('hint-button', _adBadge), findsOneWidget);
    await tapAndSettle(tester, hint);
    expect((ads.shown, c.read(powerUpProvider).hints), (1, 3));

    while (stock.consumeHint()) {}
    ads.rewardedReady.value = false;
    await tapAndSettle(tester, hint);
    expect(ads.shown, 1);
    await tapAndSettle(tester, find.byKey(const ValueKey('buy-with-coins')));
    expect(c.read(powerUpProvider).hints, 3);
  });
}
