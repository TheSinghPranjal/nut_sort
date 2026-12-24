import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/services/ad_service.dart';
import 'package:nut_sort/shared/widgets/banner_slot.dart';

class _Banner extends StatelessWidget implements DisposableBanner {
  const _Banner(this.onRelease);
  final VoidCallback onRelease;
  @override
  void release() => onRelease();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 50);
}

class _Ads extends NoAdService {
  final banner = Completer<Widget?>();
  @override
  Future<Widget?> createBanner(int width) => banner.future;
}

void main() {
  for (final late in [false, true]) {
    testWidgets('banner is released once (loads after leaving: $late)', (
      tester,
    ) async {
      final ads = _Ads();
      var released = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [adServiceProvider.overrideWithValue(ads)],
          child: const MaterialApp(home: BannerSlot()),
        ),
      );
      if (!late) {
        ads.banner.complete(_Banner(() => released++));
        await tester.pump();
        expect(find.byType(_Banner), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
      if (late) ads.banner.complete(_Banner(() => released++));
      await tester.pump();
      expect(released, 1);
    });
  }
}
