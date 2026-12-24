import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/ad_service.dart';

/// Banner for non-gameplay screens. Takes no space until an ad has loaded.
class BannerSlot extends ConsumerStatefulWidget {
  const BannerSlot({super.key});

  @override
  ConsumerState<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends ConsumerState<BannerSlot> {
  Future<Widget?>? _banner;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _banner ??= ref
        .read(adServiceProvider)
        .createBanner(MediaQuery.sizeOf(context).width.truncate());
  }

  @override
  void dispose() {
    // Also covers a banner that arrives after the player has left the screen.
    unawaited(
      _banner?.then((banner) {
        if (banner case final DisposableBanner b) b.release();
      }, onError: (Object _) {}),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget?>(
    future: _banner,
    builder: (_, snapshot) => snapshot.data ?? const SizedBox.shrink(),
  );
}
