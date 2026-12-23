import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// Proportions shared by nuts and bolts, in units of the nut's corner radius.
abstract final class HardwareMetrics {
  /// How flat circles look from the camera's height.
  static const tilt = .34;
  static const nutThickness = .68;
  static const holeRadius = .47;
  static const shaftRadius = .37;

  /// Half the height of a nut's top face.
  static const topHalf = tilt * .8660254;

  /// Full drawn height of a single nut.
  static const nutHeight = nutThickness + 2 * topHalf;
}

/// Draws a hexagonal nut as a shaded prism, so it can really rotate.
abstract final class NutArt {
  /// [center] is the middle of the hole on the top face; [radius] is measured
  /// to a corner. [rotation] spins the nut around the bolt.
  ///
  /// [mystery] blends from the real coating (0) to the hidden one (1).
  static void paint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
    double rotation = 0,
    double mystery = 0,
    bool locked = false,
    int lockCount = 0,
    double glow = 0,
  }) {
    const tilt = HardwareMetrics.tilt;
    final h = radius * HardwareMetrics.nutThickness;
    var base = mystery > 0
        ? Color.lerp(color, AppColors.mystery, mystery)!
        : color;
    if (locked) base = Color.lerp(base, const Color(0xFFBFE3FF), .16)!;

    final corners = [
      for (var i = 0; i < 6; i++)
        center +
            Offset(
              math.cos(rotation + i * math.pi / 3) * radius,
              math.sin(rotation + i * math.pi / 3) * radius * tilt,
            ),
    ];
    final down = Offset(0, h);

    if (glow > 0) {
      final rect = Rect.fromCenter(
        center: center + Offset(0, h * .45),
        width: radius * 3.5,
        height: radius * 2.9,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              base.withValues(alpha: .6 * glow),
              base.withValues(alpha: 0),
            ],
            stops: const [.35, 1],
          ).createShader(rect),
      );
    }

    // Silhouette in the darkest shade; its round joins soften every corner.
    final edge = _shade(base, -.46);
    final outline = Path();
    final front = <int>[];
    for (var i = 0; i < 6; i++) {
      final a = corners[i], b = corners[(i + 1) % 6];
      // A side faces the camera when its outward normal points down-screen.
      final normal = rotation + (i + .5) * math.pi / 3;
      if (math.sin(normal) > .001) {
        front.add(i);
        outline.addPolygon([a, b, b + down, a + down], true);
      }
    }
    final top = Path()..addPolygon(corners, true);
    outline.addPath(top, Offset.zero);
    canvas.drawPath(
      outline,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = radius * .12,
    );

    for (final i in front) {
      _paintSide(
        canvas,
        corners[i],
        corners[(i + 1) % 6],
        h,
        rotation + (i + .5) * math.pi / 3,
        base,
        radius,
      );
    }
    _paintTop(canvas, top, center, radius, base);

    if (mystery > 0) {
      _paintQuestionMark(canvas, center, radius, h, mystery);
    }
    if (locked) _paintIce(canvas, center, radius, h, lockCount);
  }

  static void _paintSide(
    Canvas canvas,
    Offset a,
    Offset b,
    double h,
    double normal,
    Color base,
    double radius,
  ) {
    // Light comes from the front left.
    final lit = math.max(0.0, math.cos(normal - math.pi * .64));
    final tone = -.34 + .40 * lit;
    final rect = Rect.fromPoints(a, b + Offset(0, h)).inflate(.5);
    final down = Offset(0, h);
    final face = Path()..addPolygon([a, b, b + down, a + down], true);
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _shade(base, tone + .16),
            _shade(base, tone),
            _shade(base, tone - .20),
          ],
          stops: const [0, .5, 1],
        ).createShader(rect),
    );

    // Glossy reflection across the upper part of the face.
    Offset at(double u, double v) => Offset.lerp(a, b, u)! + Offset(0, h * v);
    final gloss = Path()
      ..addPolygon([at(.1, .16), at(.9, .16), at(.9, .40), at(.1, .46)], true);
    canvas.drawPath(
      gloss,
      Paint()
        ..color = const Color(
          0xFFFFFFFF,
        ).withValues(alpha: .10 + .30 * lit * lit)
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = radius * .03,
    );
    // Light bouncing up from below, then the metal edge between two faces.
    canvas.drawLine(
      at(.06, .93),
      at(.94, .93),
      Paint()
        ..color = _shade(base, .25).withValues(alpha: .35)
        ..strokeWidth = radius * .045
        ..strokeCap = StrokeCap.round,
    );
    final edge = Paint()
      ..color = _shade(base, .55).withValues(alpha: .45)
      ..strokeWidth = radius * .035
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(at(.015, .08), at(.015, .88), edge);
  }

  static void _paintTop(
    Canvas canvas,
    Path top,
    Offset c,
    double radius,
    Color base,
  ) {
    const tilt = HardwareMetrics.tilt;
    final bounds = top.getBounds();
    canvas.drawPath(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_shade(base, .42), _shade(base, .14), _shade(base, -.06)],
        ).createShader(bounds),
    );
    // Bright metal rim where the coating meets the edge.
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = radius * .045
        ..color = _shade(base, .62).withValues(alpha: .85),
    );

    Rect ring(double r, [double dy = 0]) => Rect.fromCenter(
      center: c + Offset(0, dy),
      width: r * 2 * radius,
      height: r * 2 * radius * tilt,
    );
    // Round chamfer, as on machined nuts.
    canvas.drawOval(
      ring(.80),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_shade(base, .58), _shade(base, .10)],
        ).createShader(ring(.80)),
    );
    canvas.drawOval(ring(.66), Paint()..color = _shade(base, .02));
    // Hole with a visible far wall and thread.
    const hole = HardwareMetrics.holeRadius;
    canvas.drawOval(ring(hole + .05), Paint()..color = _shade(base, -.42));
    canvas.drawOval(
      ring(hole),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_shade(base, -.62), const Color(0xFF120A26)],
        ).createShader(ring(hole)),
    );
    canvas.drawArc(
      ring(hole - .04, radius * .05),
      math.pi * 1.1,
      math.pi * .8,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .03
        ..color = _shade(base, -.15).withValues(alpha: .7),
    );
    // Sparkle on the near-left corner.
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-radius * .60, -radius * .115),
        width: radius * .24,
        height: radius * .07,
      ),
      Paint()..color = const Color(0xD9FFFFFF),
    );
  }

  static void _paintQuestionMark(
    Canvas canvas,
    Offset c,
    double radius,
    double h,
    double opacity,
  ) {
    final text = TextPainter(
      text: TextSpan(
        text: '?',
        style: AppText.bold(
          radius * .68,
          color: AppColors.gold.withValues(alpha: opacity),
          shadows: [
            Shadow(
              color: const Color(0xFF2A1F55).withValues(alpha: opacity),
              offset: Offset(0, radius * .04),
              blurRadius: radius * .04,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final mid = c + Offset(0, radius * HardwareMetrics.topHalf + h * .5);
    text.paint(canvas, mid - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  static void _paintIce(
    Canvas canvas,
    Offset c,
    double radius,
    double h,
    int count,
  ) {
    final mid = c + Offset(0, radius * HardwareMetrics.topHalf + h * .46);
    // Frost streaks on the side faces.
    final frost = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..strokeWidth = radius * .05
      ..strokeCap = StrokeCap.round;
    for (final (x, y, l) in const [
      (-.78, -.14, .13),
      (-.68, .04, .12),
      (.66, -.10, .12),
      (.76, .08, .12),
    ]) {
      final p = mid + Offset(x * radius, y * radius);
      canvas.drawLine(p, p + Offset(l * radius, -l * radius), frost);
    }
    LockArt.paint(canvas, mid, radius * .34, count);
  }

  /// Positive amounts move towards white, negative towards a rich, saturated
  /// shadow of the same hue, so yellow turns amber instead of grey.
  static Color _shade(Color c, double amount) => amount >= 0
      ? Color.lerp(c, const Color(0xFFFFFFFF), amount.clamp(0, 1))!
      : Color.lerp(c, _shadow(c), (-amount * 1.25).clamp(0, 1))!;

  static Color _shadow(Color c) {
    final hsv = HSVColor.fromColor(c);
    final warm = hsv.hue > 30 && hsv.hue < 70;
    return hsv
        .withHue(warm ? hsv.hue - 20 : hsv.hue)
        .withSaturation(math.min(1, hsv.saturation * 1.15))
        .withValue(hsv.value * (warm ? .48 : .34))
        .toColor();
  }
}

/// Small gold padlock showing how many colours must be finished to open it.
abstract final class LockArt {
  static void paint(Canvas canvas, Offset c, double size, int count) {
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: size * 1.9, height: size * 1.5),
      Radius.circular(size * .38),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: c - Offset(0, size * .72),
        width: size * 1.1,
        height: size * 1.3,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * .28
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE7E9F7),
    );
    canvas.drawRRect(
      body.shift(Offset(0, size * .12)),
      Paint()..color = const Color(0x66120A2B),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE28A), AppColors.gold, AppColors.goldDark],
        ).createShader(body.outerRect),
    );
    if (count <= 0) return;
    final text = TextPainter(
      text: TextSpan(
        text: '$count',
        style: AppText.bold(size * 1.3, color: const Color(0xFF5A3208)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
}
