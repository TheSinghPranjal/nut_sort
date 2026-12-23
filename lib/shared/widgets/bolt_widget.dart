import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../art/bolt_art.dart';
import '../art/nut_art.dart';
import 'nut_widget.dart';

/// A chrome bolt with its stack of nuts. Purely visual: the caller supplies
/// every animated value.
class BoltWidget extends StatelessWidget {
  const BoltWidget({
    super.key,
    required this.geometry,
    required this.nuts,
    this.nutKeys,
    this.lift = 0,
    this.landing = 0,
    this.isLocked = false,
    this.lockCount = 0,
    this.isTemporary = false,
    this.glow = 0,
    this.glowColor = AppColors.green,
    this.crown = 0,
  });

  final BoltGeometry geometry;

  /// Bottom to top.
  final List<NutLook> nuts;

  /// Stable identity per nut, so reveal animations follow the right one.
  final List<Key>? nutKeys;

  /// 0 = top nut seated, 1 = hovering on the tip.
  final double lift;

  /// Extra height of the top nut while it bounces, in nut radii.
  final double landing;
  final bool isLocked;
  final int lockCount;
  final bool isTemporary;
  final double glow;
  final Color glowColor;

  /// Arrival of the golden cap on a finished stack, 0 to 1.
  final double crown;

  static Size sizeFor(BoltGeometry g) =>
      Size(g.radius * BoltGeometry.baseRadius * 2, g.height);

  @override
  Widget build(BuildContext context) {
    final g = geometry, size = sizeFor(g);
    final top = nuts.length - 1;
    double yOf(int slot) {
      final rest = g.slotY(slot);
      if (slot != top) return rest;
      return rest + (g.liftedY - rest) * lift - landing * g.radius;
    }

    final nutSize = NutWidget.sizeFor(g.radius);
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BoltBackPainter(
                g,
                glow,
                glowColor,
                isLocked,
                lockCount,
                isTemporary,
                nuts.isEmpty ? null : nuts.first.color,
              ),
            ),
          ),
          for (var i = 0; i < nuts.length; i++) ...[
            // A raised top nut uncovers the bolt inside the nut below it.
            if (i == top && i > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BoltFrontPainter(g, yOf(i - 1), 0),
                  ),
                ),
              ),
            Positioned(
              key: nutKeys?[i],
              left: (size.width - nutSize.width) / 2,
              top: size.height + yOf(i) - g.radius * HardwareMetrics.topHalf,
              child: NutWidget(
                look: nuts[i],
                radius: g.radius,
                // Screws up and down the thread; whole turns end flush.
                rotation: i == top ? lift * 2.0943951 : 0,
                glow: i == top ? lift : 0,
              ),
            ),
          ],
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BoltFrontPainter(
                  g,
                  nuts.isEmpty ? null : yOf(top),
                  crown,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoltBackPainter extends CustomPainter {
  const _BoltBackPainter(
    this.geometry,
    this.glow,
    this.glowColor,
    this.locked,
    this.lockCount,
    this.temporary,
    this.reflection,
  );

  final BoltGeometry geometry;
  final double glow;
  final Color glowColor;
  final bool locked;
  final int lockCount;
  final bool temporary;
  final Color? reflection;

  @override
  void paint(Canvas canvas, Size size) => BoltArt.paintBack(
    canvas,
    Offset(size.width / 2, size.height),
    geometry,
    glow: glow,
    glowColor: glowColor,
    locked: locked,
    lockCount: lockCount,
    temporary: temporary,
    reflection: reflection,
  );

  @override
  bool shouldRepaint(_BoltBackPainter old) =>
      old.geometry.radius != geometry.radius ||
      old.geometry.capacity != geometry.capacity ||
      old.glow != glow ||
      old.glowColor != glowColor ||
      old.locked != locked ||
      old.lockCount != lockCount ||
      old.temporary != temporary ||
      old.reflection != reflection;
}

class _BoltFrontPainter extends CustomPainter {
  const _BoltFrontPainter(this.geometry, this.holeY, this.crown);

  final BoltGeometry geometry;
  final double? holeY;
  final double crown;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height);
    if (holeY != null) {
      BoltArt.paintShaftFront(canvas, origin, geometry, holeY!);
    }
    BoltArt.paintCrown(canvas, origin, geometry, crown);
  }

  @override
  bool shouldRepaint(_BoltFrontPainter old) =>
      old.geometry.radius != geometry.radius ||
      old.geometry.capacity != geometry.capacity ||
      old.holeY != holeY ||
      old.crown != crown;
}
