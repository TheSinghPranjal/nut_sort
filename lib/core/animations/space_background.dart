import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// Midnight-purple backdrop with a lavender glow and slowly twinkling stars.
/// The gradients are painted once; only the light star layer repaints.
class SpaceBackground extends StatefulWidget {
  const SpaceBackground({super.key, required this.child});

  final Widget child;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Honour the system's reduce-motion setting.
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
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _SkyPainter(palette), isComplex: true),
        ),
        RepaintBoundary(
          child: CustomPaint(painter: _StarPainter(_time, palette)),
        ),
        widget.child,
      ],
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.palette);

  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.skyTop, palette.skyMid, palette.skyBottom],
          stops: const [0, .48, 1],
        ).createShader(rect),
    );
    void glow(Offset at, double radius, Color color) {
      final area = Rect.fromCircle(center: at, radius: radius);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(area),
      );
    }

    glow(
      Offset(size.width * .5, size.height * .42),
      size.longestSide * .52,
      palette.glow.withValues(alpha: palette.isDark ? .36 : .28),
    );
    glow(
      Offset(size.width * .05, size.height * .08),
      size.width * .7,
      palette.glowBlue.withValues(alpha: .14),
    );
    glow(
      Offset(size.width, size.height * .92),
      size.width * .8,
      palette.glowPink.withValues(alpha: .10),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => oldDelegate.palette != palette;
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.time, this.palette) : super(repaint: time);

  final Animation<double> time;
  final AppPalette palette;

  static final _stars = () {
    final random = math.Random(11);
    return List.generate(46, (_) {
      return (
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: .5 + random.nextDouble() * 1.3,
        phase: random.nextDouble() * math.pi * 2,
        // Whole numbers of cycles, so the loop has no visible seam.
        twinkles: 3 + random.nextInt(6),
        drifts: random.nextDouble() < .28,
      );
    });
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final paint = Paint();
    for (final s in _stars) {
      final wave = math.sin(t * math.pi * 2 * s.twinkles + s.phase);
      final y = s.drifts ? (s.y - t) % 1.0 : s.y;
      final at = Offset(s.x * size.width, y * size.height);
      final alpha = .28 + .30 * wave;
      paint.color = palette.secondary.withValues(alpha: alpha * .28);
      canvas.drawCircle(at, s.size * 2.8, paint);
      paint.color = palette.star.withValues(
        alpha: palette.isDark ? alpha + .18 : (alpha + .18) * .55,
      );
      canvas.drawCircle(at, s.size, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
