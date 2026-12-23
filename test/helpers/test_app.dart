import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/app/app.dart';
import 'package:nut_sort/app/bootstrap.dart';
import 'package:nut_sort/core/audio/audio_manager.dart';
import 'package:nut_sort/core/services/key_value_store.dart';
import 'package:nut_sort/features/gameplay/domain/usecases/find_hint.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real object graph on in-memory storage. Passing the same [store] again
/// simulates closing and reopening the app.
Future<List<Override>> testOverrides({
  KeyValueStore? store,
  AudioManager? audio,
}) async {
  final preferences = await SharedPreferences.getInstance();
  return [
    ...await createOverrides(
      store: store ?? MemoryKeyValueStore(),
      preferences: preferences,
    ),
    audioManagerProvider.overrideWithValue(audio ?? SilentAudioManager()),
    // Isolates cannot run inside the fake-time zone of widget tests.
    hintFinderProvider.overrideWithValue((bolts) async => findHint(bolts)),
  ];
}

Future<ProviderContainer> testContainer({
  KeyValueStore? store,
  AudioManager? audio,
}) async {
  final container = ProviderContainer(
    overrides: await testOverrides(store: store, audio: audio),
  );
  addTearDown(container.dispose);
  return container;
}

/// Starts the whole app on a phone-sized screen with endless animations off.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  KeyValueStore? store,
  Size size = const Size(390, 844),
  EdgeInsets padding = const EdgeInsets.only(top: 47, bottom: 34),
  bool reduceMotion = true,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = FakeViewPadding(
      top: padding.top * 2,
      bottom: padding.bottom * 2,
    );
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduceMotion);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final overrides = await tester.runAsync(() => testOverrides(store: store));
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: overrides!,
      child: const RepaintBoundary(key: ValueKey('root'), child: NutSortApp()),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  // Font loading can schedule a relayout after the first frame. Drain it so
  // disposing the tree at the end of the test does not fail the binding.
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  return ProviderScope.containerOf(tester.element(find.byType(NutSortApp)));
}

Finder boltFinder(int id) => find.byKey(ValueKey('bolt-$id'));

/// Taps and lets every flight, bounce and popup finish.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

Future<void> settle(WidgetTester tester, [int ms = 700]) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
