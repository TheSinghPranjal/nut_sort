import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/art/bolt_art.dart';

/// The game's emblem: arched candy letters in front of a bolt, above a golden
/// ribbon with the subtitle. Scales to the space it is given.
class GameLogo extends StatelessWidget {
  const GameLogo({super.key});

  /// Design size; everything below is laid out in these units.
  static const size = Size(570, 296);

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'Nut Sort. ${context.l10n.subtitle}',
    excludeSemantics: true,
    child: FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _LogoPainter()),
              ),
            ),
            Positioned(
              left: 100,
              right: 100,
              top: 192,
              height: 56,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.subtitle,
                  maxLines: 1,
                  // The logo is artwork; it ignores the text size setting.
                  textScaler: TextScaler.noScaling,
                  style: AppText.bold(
                    41,
                    height: 1.2,
                    color: const Color(0xFF6B1240),
                  ).copyWith(letterSpacing: 3),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  /// Letter, centre x, face colour, outline colour.
  static const _letters = [
    ('N', 58.0, Color(0xFFFF3D68), Color(0xFF9C0F3C)),
    ('U', 143.0, Color(0xFFFFA914), Color(0xFFA84A08)),
    ('T', 214.0, Color(0xFFFFC21A), Color(0xFFA85A08)),
    ('S', 307.0, Color(0xFF35CF2B), Color(0xFF0B6B2B)),
    ('O', 378.0, Color(0xFF1F9BFF), Color(0xFF0B3FA8)),
    ('R', 450.0, Color(0xFFFF4E9E), Color(0xFF9C1560)),
    ('T', 517.0, Color(0xFFB45BFF), Color(0xFF5A1BA8)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _paintHardware(canvas);
    _paintSparks(canvas);
    // Whole-word layers, so no letter's outline covers its neighbour's face.
    _eachLetter(canvas, (letter, face, dark) {
      _glyph(canvas, letter, const Color(0xFF2A0B78), stroke: 34, dy: 9);
    });
    _eachLetter(canvas, (letter, face, dark) {
      _glyph(canvas, letter, const Color(0xFF5A20B8), stroke: 30);
    });
    _eachLetter(canvas, (letter, face, dark) {
      _glyph(canvas, letter, dark, stroke: 15, dy: 5);
      _glyph(canvas, letter, dark, stroke: 13);
    });
    _eachLetter(canvas, (letter, face, dark) {
      final deep = Color.lerp(face, dark, .30)!;
      _glyph(canvas, letter, deep, stroke: 3);
      _glyph(
        canvas,
        letter,
        face,
        dy: -2,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(face, Colors.white, .42)!, face, deep],
          stops: const [.2, .52, .86],
        ),
      );
    });
    _paintRibbon(canvas);
  }

  void _eachLetter(Canvas canvas, void Function(String, Color, Color) draw) {
    for (final (letter, x, face, dark) in _letters) {
      final dx = x - 286;
      const bend = .00052;
      canvas
        ..save()
        ..translate(x, 126 + bend * dx * dx)
        ..rotate(2 * bend * dx * .85);
      draw(letter, face, dark);
      canvas.restore();
    }
  }

  void _glyph(
    Canvas canvas,
    String letter,
    Color color, {
    double stroke = 0,
    double dy = 0,
    Gradient? gradient,
  }) {
    TextPainter layout(Paint paint) => TextPainter(
      text: TextSpan(
        text: letter,
        style: AppText.bold(122, height: 1.1).copyWith(foreground: paint),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final paint = Paint()..color = color;
    if (stroke > 0) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke;
    }
    var text = layout(paint);
    final at = Offset(-text.width / 2, -text.height / 2 + dy);
    if (gradient != null) {
      final height = text.height, width = text.width;
      text.dispose();
      text = layout(
        Paint()..shader = gradient.createShader(at & Size(width, height)),
      );
    }
    text.paint(canvas, at);
    text.dispose();
  }

  void _paintHardware(Canvas canvas) {
    // A steel ring peeking out behind the letters.
    final ring = Rect.fromCenter(
      center: const Offset(286, 112),
      width: 176,
      height: 150,
    );
    void arc(double width, Paint paint) => canvas.drawArc(
      ring,
      math.pi,
      math.pi,
      false,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    arc(34, Paint()..color = const Color(0xFF2A0B78));
    arc(
      24,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCE1F5), Color(0xFF7C83B0)],
        ).createShader(ring),
    );
    arc(4, Paint()..color = const Color(0x99FFFFFF));

    canvas
      ..save()
      ..translate(296, 110)
      ..rotate(.20);
    const bolt = BoltGeometry(radius: 84, capacity: 1);
    final tip = bolt.tipY;
    // Align the tip with the local origin, 92 units up.
    final origin = Offset(0, -86 - tip);
    canvas.drawLine(
      const Offset(0, -90),
      Offset.zero,
      Paint()
        ..color = const Color(0xFF2A0B78)
        ..strokeWidth = 74,
    );
    BoltArt.paintShaftFront(canvas, origin, bolt, tip + 90);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -86), width: 34, height: 11),
      Paint()..color = const Color(0xFF6A7099),
    );
    canvas.restore();
  }

  void _paintSparks(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFFFFE38A)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in const [
      (Offset(29, 60), Offset(45, 74)),
      (Offset(14, 83), Offset(34, 88)),
      (Offset(474, 46), Offset(467, 62)),
      (Offset(504, 60), Offset(486, 71)),
    ]) {
      canvas.drawLine(a, b, paint);
    }
  }

  void _paintRibbon(Canvas canvas) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 5
      ..color = const Color(0xFFB85A08);
    for (final mirrored in const [false, true]) {
      canvas.save();
      if (mirrored) {
        canvas
          ..translate(570, 0)
          ..scale(-1, 1);
      }
      final tail = Path()
        ..moveTo(130, 224)
        ..lineTo(38, 236)
        ..lineTo(60, 260)
        ..lineTo(45, 288)
        ..quadraticBezierTo(90, 286, 130, 272)
        ..close();
      canvas
        ..drawPath(tail, outline)
        ..drawPath(
          tail,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFB31A), Color(0xFFF08A0C)],
            ).createShader(tail.getBounds()),
        );
      final fold = Path()
        ..moveTo(82, 262)
        ..lineTo(130, 256)
        ..lineTo(130, 273)
        ..close();
      canvas.drawPath(fold, Paint()..color = const Color(0xFFB04A06));
      canvas.restore();
    }
    final band = Path()
      ..moveTo(82, 194)
      ..quadraticBezierTo(285, 176, 488, 194)
      ..lineTo(488, 262)
      ..quadraticBezierTo(285, 244, 82, 262)
      ..close();
    canvas
      ..drawPath(
        band.shift(const Offset(0, 6)),
        Paint()
          ..color = const Color(0x662A0B78)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawPath(band, outline)
      ..drawPath(
        band,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE34D), Color(0xFFFFC414), Color(0xFFFFA90F)],
          ).createShader(band.getBounds()),
      )
      ..drawPath(
        Path()
          ..moveTo(90, 199)
          ..quadraticBezierTo(285, 181, 480, 199),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xB3FFF8C8),
      );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
