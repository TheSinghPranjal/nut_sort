import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Haptic { selection, light, medium, success }

class HapticService {
  bool enabled = true;

  void play(Haptic kind) {
    if (!enabled) return;
    unawaited(
      switch (kind) {
        Haptic.selection => HapticFeedback.selectionClick(),
        Haptic.light => HapticFeedback.lightImpact(),
        Haptic.medium => HapticFeedback.mediumImpact(),
        Haptic.success => HapticFeedback.heavyImpact(),
      }.catchError((Object _) {}),
    );
  }
}

final hapticServiceProvider = Provider<HapticService>((ref) => HapticService());
