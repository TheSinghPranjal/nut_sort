@Tags(['screenshots'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nut_sort/core/constants/app_assets.dart';
import 'package:nut_sort/core/services/key_value_store.dart';
import 'package:nut_sort/features/gameplay/presentation/providers/game_controller.dart';
import 'package:nut_sort/features/island/domain/island.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Decodes the backdrop into the image cache, as real time stands still later.
Future<void> _loadMeadow() {
  final done = Completer<void>();
  const AssetImage(AppAssets.meadow)
      .resolve(ImageConfiguration(bundle: rootBundle, devicePixelRatio: 2))
      .addListener(ImageStreamListener((_, _) => done.complete()));
  return done.future;
}

/// Renders every screen to build/screenshots for visual review:
///   flutter test --dart-define=screenshots=true test/widget/screenshots_test.dart
void main() {
  Future<void> shot(WidgetTester tester, String name) async {
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('root')),
      );
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/screenshots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  MemoryKeyValueStore advancedSave() => MemoryKeyValueStore()
    ..data.addAll({
      'progress':
          '{"v":1,"data":{"unlocked":2000,"last":57,"stars":{${[for (var i = 1; i <= 56; i++) '"$i":${1 + (i * 7) % 3}'].join(',')}},"best":{}}}',
      'wallet': '{"v":1,"data":{"coins":1240,"screws":86,"rewarded":[]}}',
      'island':
          '{"v":1,"data":{"built":[${IslandCatalog.items.map((i) => '"${i.id}"').join(',')}]}}',
    });

  testWidgets('screens', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await _loadMeadow();
      for (final a in [
        ...AppAssets.allIcons,
        AppAssets.islandBase,
        for (final i in IslandCatalog.items) AppAssets.islandObject(i.id),
      ]) {
        final loader = SvgAssetLoader(a);
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      }
    });
    for (final (label, size) in [
      ('phone', const Size(390, 844)),
      ('small', const Size(320, 568)),
      ('tablet', const Size(820, 1180)),
    ]) {
      final container = await pumpApp(
        tester,
        store: advancedSave(),
        size: size,
      );
      Future<void> open(String path) async {
        GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
        await settle(tester, 1500);
      }

      await shot(tester, '${label}_home');
      await open('/levels');
      await shot(tester, '${label}_levels');
      await open('/island');
      await shot(tester, '${label}_island');
      for (final id in [1, 8, 20, 28, 50, 72, 100, 1000, 1505, 2000]) {
        await open('/game/$id');
        if (id == 20 || id == 72) {
          container.read(gameControllerProvider(id).notifier).tapBolt(0);
          await settle(tester);
        }
        await shot(tester, '${label}_game_$id');
      }
      await tapAndSettle(tester, find.byKey(const ValueKey('settings-button')));
      await shot(tester, '${label}_settings');
      await tester.tapAt(const Offset(5, 60));
      await settle(tester);
      await open('/game/3');
      final game = container.read(gameControllerProvider(3).notifier);
      for (final m
          in container.read(gameControllerProvider(3)).level.solution) {
        game.tapBolt(m.sourceBoltId);
        game.tapBolt(m.destinationBoltId);
        await settle(tester, 300);
      }
      await settle(tester, 3000);
      await shot(tester, '${label}_victory');
      await tester.pumpWidget(const SizedBox());
    }
    // The meadow screens must stay readable when the app is in light mode.
    SharedPreferences.setMockInitialValues({'settings.appearance': 'light'});
    await pumpApp(tester, store: advancedSave());
    await shot(tester, 'light_home');
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go('/game/8');
    await settle(tester, 1500);
    await shot(tester, 'light_game_8');
  }, skip: !const bool.fromEnvironment('screenshots'));
}
