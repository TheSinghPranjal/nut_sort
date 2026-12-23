import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../core/theme/app_colors.dart';
import 'nut_art.dart';

/// Where everything sits on one bolt. Origin is the middle of the base's
/// underside; y grows downwards, so the bolt extends to negative y.
class BoltGeometry {
  const BoltGeometry({required this.radius, required this.capacity});

  /// Corner radius of the nuts on this bolt.
  final double radius;
  final int capacity;

  static const _baseHeight = .65;
  static const _protrusion = .50;
  static const baseRadius = 1.12;

  /// Space for a selected nut hovering on the tip.
  static const _liftRoom = HardwareMetrics.topHalf + .22;

  /// Total height from under the base to above a lifted nut, per unit radius.
  static double heightUnits(int capacity) =>
      _baseHeight +
      capacity * HardwareMetrics.nutThickness +
      _protrusion +
      _liftRoom;

  double get height => heightUnits(capacity) * radius;

  /// Top face centre of the base, where the lowest nut rests.
  double get seatY => -_baseHeight * radius;
  double get tipY =>
      seatY - (capacity * HardwareMetrics.nutThickness + _protrusion) * radius;

  /// Centre of the top face of the nut in [slot] (0 = bottom).
  double slotY(int slot) =>
      seatY - (slot + 1) * HardwareMetrics.nutThickness * radius;

  /// Centre of the top face of a selected nut: hovering on the tip.
  double get liftedY => tipY - .06 * radius;
}

/// Draws the chrome bolt in two passes: [paintBack] goes behind the nuts and
/// [paintShaftFront] redraws the part of the shaft rising out of a nut's hole.
abstract final class BoltArt {
  static const _chrome = LinearGradient(
    colors: [
      Color(0xFF5B5F86),
      Color(0xFFA9AFD0),
      Color(0xFFFDFDFF),
      Color(0xFFC3C8E2),
      Color(0xFF8087AE),
      Color(0xFF4A4D74),
      Color(0xFF777DA6),
    ],
    stops: [0, .16, .32, .48, .68, .90, 1],
  );

  static void paintBack(
    Canvas canvas,
    Offset origin,
    BoltGeometry g, {
    double glow = 0,
    Color glowColor = AppColors.green,
    bool locked = false,
    int lockCount = 0,
    bool temporary = false,
    Color? reflection,
  }) {
    final r = g.radius;
    if (glow > 0) {
      final rect = Rect.fromCenter(
        center: origin + Offset(0, (g.seatY + g.tipY) / 2),
        width: r * 3.1,
        height: (g.seatY - g.tipY) + r * 2.6,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              glowColor.withValues(alpha: .62 * glow),
              glowColor.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
    _paintReflection(canvas, origin, r, reflection ?? const Color(0xFFC9B8FF));
    _paintShadow(canvas, origin, r);
    _paintBase(canvas, origin, g, temporary, glow, glowColor);
    _paintShaft(canvas, origin, g, fromY: g.seatY);
    if (locked) {
      // Veil the bolt and hang a padlock on it.
      final w = HardwareMetrics.shaftRadius * r;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            origin.dx - w,
            origin.dy + g.tipY - w * .4,
            origin.dx + w,
            origin.dy + g.seatY,
          ),
          Radius.circular(w * .6),
        ),
        Paint()..color = const Color(0x99201546),
      );
      LockArt.paint(
        canvas,
        origin + Offset(0, (g.seatY + g.tipY) / 2),
        r * .52,
        lockCount,
      );
    }
  }

  /// Draws the shaft from its tip down into the hole of a nut whose top face
  /// is centred at [holeY].
  static void paintShaftFront(
    Canvas canvas,
    Offset origin,
    BoltGeometry g,
    double holeY,
  ) {
    if (holeY <= g.tipY) return;
    _paintShaft(canvas, origin, g, fromY: holeY);
  }

  /// The stack's colour mirrored in the glossy floor.
  static void _paintReflection(Canvas canvas, Offset o, double r, Color color) {
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(o.dx - r * 2, o.dy - r * .3, o.dx + r * 2, o.dy + r * 2),
      );
    _softOval(canvas, o, r * 1.25, r * 1.8, [
      color.withValues(alpha: .62),
      color.withValues(alpha: .26),
      color.withValues(alpha: 0),
    ]);
    canvas.restore();
  }

  static void _paintShadow(Canvas canvas, Offset o, double r) => _softOval(
    canvas,
    o - Offset(0, r * .06),
    r * 1.4,
    r * .56,
    const [Color(0xB3140650), Color(0x8C140650), Color(0x00140650)],
  );

  /// A radial gradient stretched to an ellipse with radii [rx] and [ry].
  static void _softOval(
    Canvas canvas,
    Offset center,
    double rx,
    double ry,
    List<Color> colors,
  ) {
    final circle = Rect.fromCircle(center: Offset.zero, radius: rx);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1, ry / rx)
      ..drawOval(
        circle,
        Paint()
          ..shader = RadialGradient(
            colors: colors,
            stops: const [0, .6, 1],
          ).createShader(circle),
      )
      ..restore();
  }

  static void _paintBase(
    Canvas canvas,
    Offset o,
    BoltGeometry g,
    bool temporary,
    double glow,
    Color glowColor,
  ) {
    final r = g.radius, w = BoltGeometry.baseRadius * r;
    final ry = w * HardwareMetrics.tilt;
    final top = o + Offset(0, g.seatY);
    final thickness = r * .26;
    Rect oval(Offset c, double k) =>
        Rect.fromCenter(center: c, width: w * 2 * k, height: ry * 2 * k);

    final side = Path()
      ..moveTo(top.dx - w, top.dy)
      ..lineTo(top.dx - w, top.dy + thickness)
      ..arcTo(oval(top + Offset(0, thickness), 1), math.pi, -math.pi, false)
      ..lineTo(top.dx + w, top.dy)
      ..close();
    final tint = temporary
        ? const LinearGradient(
            colors: [
              Color(0xFF9C6410),
              Color(0xFFFFD66B),
              Color(0xFFFFF3C4),
              Color(0xFFF0AE35),
              Color(0xFF8C560B),
            ],
            stops: [0, .2, .36, .66, 1],
          )
        : _chrome;
    final sideRect = Rect.fromLTRB(
      top.dx - w,
      top.dy,
      top.dx + w,
      top.dy + thickness + ry,
    );
    canvas.drawPath(side, Paint()..shader = tint.createShader(sideRect));
    canvas.drawPath(
      side,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00150C35), Color(0x8C150C35)],
          stops: [.35, 1],
        ).createShader(sideRect),
    );
    canvas.drawOval(
      oval(top, 1),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: temporary
              ? const [Color(0xFFFFF0B8), Color(0xFFF2B33B), Color(0xFFB87514)]
              : const [Color(0xFFF6F7FF), Color(0xFFAEB4D6), Color(0xFF6C7199)],
        ).createShader(oval(top, 1)),
    );
    canvas.drawOval(
      oval(top, .98),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .05
        ..color = glow > 0
            ? Color.lerp(const Color(0xCCFFFFFF), glowColor, glow)!
            : const Color(0xB3FFFFFF),
    );
    // Contact shadow around the shaft.
    canvas.drawOval(oval(top, .52), Paint()..color = const Color(0x66241957));
  }

  static void _paintShaft(
    Canvas canvas,
    Offset o,
    BoltGeometry g, {
    required double fromY,
  }) {
    final r = g.radius, w = HardwareMetrics.shaftRadius * r;
    final ry = w * HardwareMetrics.tilt;
    final tip = o.dy + g.tipY, bottom = o.dy + fromY;
    final rect = Rect.fromLTRB(o.dx - w, tip - ry, o.dx + w, bottom + ry);
    final capRect = Rect.fromCenter(
      center: Offset(o.dx, tip),
      width: w * 2,
      height: ry * 2,
    );
    final body = Path()
      ..moveTo(o.dx - w, tip)
      ..lineTo(o.dx - w, bottom)
      ..arcTo(
        Rect.fromCenter(
          center: Offset(o.dx, bottom),
          width: w * 2,
          height: ry * 2,
        ),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(o.dx + w, tip)
      ..close();

    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(rect, Paint()..shader = _chrome.createShader(rect));
    // Helical thread: each groove is a dark line with a lit ridge below it.
    // Anchored to the tip so both passes line up exactly.
    final pitch = r * .17;
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * .34
      ..color = const Color(0x9E34305E);
    final ridge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * .20
      ..color = const Color(0xB3FFFFFF);
    for (var y = tip + pitch * .9; y < bottom + ry + pitch; y += pitch) {
      Path thread(double dy) => Path()
        ..moveTo(o.dx - w, y + dy + pitch * .22)
        ..quadraticBezierTo(
          o.dx,
          y + dy + ry * 1.7,
          o.dx + w,
          y + dy - pitch * .22,
        );
      canvas.drawPath(thread(0), groove);
      canvas.drawPath(thread(pitch * .30), ridge);
    }
    // Cylinder shading over the thread.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x80201850),
            Color(0x00201850),
            Color(0x33FFFFFF),
            Color(0x00201850),
            Color(0x8C201850),
          ],
          stops: [0, .22, .34, .55, 1],
        ).createShader(rect),
    );
    canvas.restore();

    canvas.drawOval(
      capRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFC9CEE8), Color(0xFF8B91B8)],
        ).createShader(capRect),
    );
    canvas.drawOval(
      capRect.deflate(r * .02),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .03
        ..color = const Color(0xCCFFFFFF),
    );
  }

  /// Golden dome that crowns a finished stack. [t] 0..1 plays the arrival.
  static void paintCrown(
    Canvas canvas,
    Offset origin,
    BoltGeometry g,
    double t,
  ) {
    if (t <= 0) return;
    final r = g.radius, w = r * .52;
    final drop = (1 - Curves.easeOutBack.transform(t)) * r * 1.1;
    final c = origin + Offset(0, g.tipY + r * .10 - drop);
    final alpha = (t * 2.5).clamp(0.0, 1.0);
    final rect = Rect.fromLTRB(
      c.dx - w,
      c.dy - w * 1.05,
      c.dx + w,
      c.dy + w * .5,
    );
    canvas.saveLayer(
      rect.inflate(r * .2),
      Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
    );
    final dome = Path()
      ..moveTo(c.dx - w, c.dy)
      ..cubicTo(
        c.dx - w,
        c.dy - w * 1.25, //
        c.dx + w,
        c.dy - w * 1.25,
        c.dx + w,
        c.dy,
      )
      ..arcTo(
        Rect.fromCenter(
          center: c,
          width: w * 2,
          height: w * 2 * HardwareMetrics.tilt,
        ),
        0,
        math.pi,
        false,
      )
      ..close();
    canvas.drawPath(
      dome,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFB8740F),
            Color(0xFFFFE08A),
            Color(0xFFFFF8DC),
            Color(0xFFFFC947),
            Color(0xFFA9650B),
          ],
          stops: [0, .22, .36, .62, 1],
        ).createShader(rect),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: c,
        width: w * 1.96,
        height: w * 2 * HardwareMetrics.tilt,
      ),
      .1,
      math.pi - .2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .06
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFEDB0),
    );
    canvas.restore();
  }
}
