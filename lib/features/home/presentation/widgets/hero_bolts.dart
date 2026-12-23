import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/art/bolt_art.dart';
import '../../../../shared/art/nut_art.dart';

/// The home illustration: three bolts, with a nut endlessly screwing itself
/// off one and onto another's matching stack.
class HeroBolts extends StatefulWidget {
  const HeroBolts({super.key});

  @override
  State<HeroBolts> createState() => _HeroBoltsState();
}

class _HeroBoltsState extends State<HeroBolts>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(painter: _HeroPainter(_time), size: Size.infinite),
    ),
  );
}

class _HeroPainter extends CustomPainter {
  _HeroPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width / 8.2, size.height / 6.4);
    final baseline = size.height * .5 + r * 2.75;
    _floor(canvas, Offset(size.width / 2, baseline - r * .25), r);
    final glow = Rect.fromCircle(
      center: Offset(size.width / 2, baseline - r * 2.2),
      radius: r * 5,
    );
    canvas.drawOval(
      glow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x66A18BFF), Color(0x00A18BFF)],
        ).createShader(glow),
    );

    final t = time.value;
    final cx = size.width / 2;
    final left = Offset(cx - r * 2.65, baseline - r * .35);
    final right = Offset(cx + r * 2.65, baseline - r * .35);
    final middle = Offset(cx, baseline);
    final small = BoltGeometry(radius: r * .92, capacity: 4);
    final tall = BoltGeometry(radius: r * 1.08, capacity: 5);

    // One nut commutes between the side bolts: there and back per loop.
    final outward = t < .5;
    final leg = Curves.easeInOutCubic.transform(
      ((outward ? t * 2 : t * 2 - 1) / .72).clamp(0, 1),
    );
    final at = outward ? leg : 1 - leg;

    _bolt(canvas, left, small, const [4, 4, 2]);
    _bolt(canvas, right, small, const [0, 3, 2]);
    _bolt(canvas, middle, tall, const [7, 6, 1, 3, 0]);
    _traveller(canvas, left, right, small, at);
  }

  /// Rings of light on the floor around the bolts.
  void _floor(Canvas canvas, Offset center, double r) {
    for (final (width, height, line, colors) in const [
      (10.4, 2.0, .05, [Color(0x007A6BFF), Color(0x807A6BFF)]),
      (8.8, 1.55, .07, [Color(0x00FF9AD8), Color(0xCCFFA08A)]),
    ]) {
      final rect = Rect.fromCenter(
        center: center,
        width: width * r,
        height: height * r,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line * r
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.center,
            colors: colors,
          ).createShader(rect),
      );
    }
  }

  void _bolt(Canvas canvas, Offset o, BoltGeometry g, List<int> nuts) {
    BoltArt.paintBack(canvas, o, g, reflection: AppColors.nuts[nuts.first]);
    for (var i = 0; i < nuts.length; i++) {
      NutArt.paint(
        canvas,
        center: o + Offset(0, g.slotY(i)),
        radius: g.radius,
        color: AppColors.nuts[nuts[i]],
      );
    }
    BoltArt.paintShaftFront(canvas, o, g, g.slotY(nuts.length - 1));
  }

  void _traveller(
    Canvas canvas,
    Offset from,
    Offset to,
    BoltGeometry g,
    double t,
  ) {
    final seat = g.slotY(3), tip = g.liftedY - g.radius * .1;
    const edge = .24; // share of the trip spent on each thread
    late Offset at;
    var spin = 0.0;
    Offset? threaded;
    if (t < edge) {
      at = from + Offset(0, seat + (tip - seat) * t / edge);
      spin = t / edge * math.pi * 2 / 3;
      threaded = from;
    } else if (t > 1 - edge) {
      final k = (1 - t) / edge;
      at = to + Offset(0, seat + (tip - seat) * k);
      spin = k * math.pi * 2 / 3;
      threaded = to;
    } else {
      final k = (t - edge) / (1 - 2 * edge);
      at =
          Offset.lerp(from, to, k)! +
          Offset(0, tip - math.sin(k * math.pi) * g.radius * 1.9);
      spin = k * math.pi * 2 / 3;
    }
    NutArt.paint(
      canvas,
      center: at,
      radius: g.radius,
      color: AppColors.nuts[2],
      rotation: spin,
      glow: threaded == null ? .7 : .25,
    );
    if (threaded != null) {
      BoltArt.paintShaftFront(canvas, threaded, g, at.dy - threaded.dy);
    }
  }

  @override
  bool shouldRepaint(_HeroPainter old) => false;
}
