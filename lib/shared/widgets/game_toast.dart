import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';

OverlayEntry? _current;
Timer? _timer;

/// Shows a short message near the bottom of the screen, replacing any other.
void showGameToast(BuildContext context, String message) {
  _remove();
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 24,
      right: 24,
      bottom: MediaQuery.paddingOf(context).bottom + 130,
      child: IgnorePointer(child: _Toast(message)),
    ),
  );
  _current = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  _timer = Timer(const Duration(milliseconds: 2400), _remove);
}

void _remove() {
  _timer?.cancel();
  _timer = null;
  _current?.remove();
  _current = null;
}

class _Toast extends StatelessWidget {
  const _Toast(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          decoration: BoxDecoration(
            color: palette.toast,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.panelBorder, width: 1.6),
            boxShadow: [BoxShadow(color: palette.shadow, blurRadius: 18)],
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.semiBold(
                16,
              ).copyWith(decoration: TextDecoration.none),
            ),
          ),
        ),
      ),
    );
  }
}
