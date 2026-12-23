import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../art/nut_art.dart';

/// Visual description of a nut, independent of the puzzle's entities.
class NutLook {
  const NutLook(
    this.colorId, {
    this.isMystery = false,
    this.isLocked = false,
    this.lockCount = 0,
  });

  final int colorId;
  final bool isMystery;
  final bool isLocked;
  final int lockCount;

  /// Visible coating; never gives a mystery nut away.
  Color get color => isMystery ? AppColors.mystery : AppColors.nuts[colorId];

  @override
  bool operator ==(Object other) =>
      other is NutLook &&
      other.colorId == colorId &&
      other.isMystery == isMystery &&
      other.isLocked == isLocked &&
      other.lockCount == lockCount;

  @override
  int get hashCode => Object.hash(colorId, isMystery, isLocked, lockCount);
}

/// A hexagonal nut. When [look] stops being a mystery, the nut spins once
/// while its real coating fades in.
class NutWidget extends StatelessWidget {
  const NutWidget({
    super.key,
    required this.look,
    required this.radius,
    this.rotation = 0,
    this.glow = 0,
  });

  final NutLook look;

  /// Distance from the centre to a corner.
  final double radius;
  final double rotation;
  final double glow;

  static Size sizeFor(double radius) =>
      Size(radius * 2, radius * HardwareMetrics.nutHeight);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: look.isMystery ? 1 : 0),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeInOutCubic,
    builder: (_, mystery, _) => CustomPaint(
      size: sizeFor(radius),
      painter: _NutPainter(look, radius, rotation, glow, mystery),
    ),
  );
}

class _NutPainter extends CustomPainter {
  const _NutPainter(
    this.look,
    this.radius,
    this.rotation,
    this.glow,
    this.mystery,
  );

  final NutLook look;
  final double radius;
  final double rotation;
  final double glow;
  final double mystery;

  @override
  void paint(Canvas canvas, Size size) => NutArt.paint(
    canvas,
    center: Offset(size.width / 2, radius * HardwareMetrics.topHalf),
    radius: radius,
    color: AppColors.nuts[look.colorId],
    rotation: rotation + (look.isMystery ? 0 : mystery * 3.14159265 / 1.5),
    mystery: mystery,
    locked: look.isLocked,
    lockCount: look.lockCount,
    glow: glow,
  );

  @override
  bool shouldRepaint(_NutPainter old) =>
      old.look != look ||
      old.radius != radius ||
      old.rotation != rotation ||
      old.glow != glow ||
      old.mystery != mystery;
}
