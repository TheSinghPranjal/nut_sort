import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Bobbing gold arrow that points down at a bolt (tutorial and hints).
class GuideArrow extends StatefulWidget {
  const GuideArrow({super.key, required this.size});

  final double size;

  @override
  State<GuideArrow> createState() => _GuideArrowState();
}

class _GuideArrowState extends State<GuideArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _bob.stop();
    } else if (!_bob.isAnimating) {
      _bob.repeat();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _bob,
      builder: (_, child) => Transform.translate(
        offset: Offset(
          0,
          -widget.size * .22 * math.sin(_bob.value * math.pi).abs(),
        ),
        child: child,
      ),
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: const _ArrowPainter(),
      ),
    ),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final path = Path()
      ..moveTo(s * .36, s * .08)
      ..lineTo(s * .64, s * .08)
      ..lineTo(s * .64, s * .46)
      ..lineTo(s * .90, s * .46)
      ..lineTo(s * .50, s * .94)
      ..lineTo(s * .10, s * .46)
      ..lineTo(s * .36, s * .46)
      ..close();
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = s * w;
    canvas.drawPath(
      path.shift(Offset(0, s * .04)),
      stroke(const Color(0x80060316), .20),
    );
    canvas.drawPath(path, stroke(Colors.white, .18));
    canvas.drawPath(path, stroke(AppColors.gold, .08));
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE28A), AppColors.gold],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => false;
}
