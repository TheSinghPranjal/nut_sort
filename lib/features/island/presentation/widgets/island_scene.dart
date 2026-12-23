import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../domain/island.dart';

/// The island with everything built so far. A newly built item drops in with
/// a puff of colour.
class IslandScene extends StatelessWidget {
  const IslandScene({super.key, required this.built, this.justBuilt});

  final Set<String> built;
  final String? justBuilt;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.18,
    child: LayoutBuilder(
      builder: (_, box) {
        final side = box.maxWidth;
        final top = box.maxHeight - side; // the picture's sky is cropped
        // Far items first, so nearer ones overlap them.
        final items = [
          for (final i in IslandCatalog.items)
            if (built.contains(i.id)) i,
        ]..sort((a, b) => a.y.compareTo(b.y));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: top,
              child: AppIcon(AppAssets.islandBase, size: side),
            ),
            for (final item in items)
              Positioned(
                key: ValueKey('built-${item.id}'),
                left: (item.x - item.size / 2) * side,
                // Artwork touches the ground at 93% of its height.
                top: top + (item.y - item.size * .93) * side,
                child: _Construction(
                  animate: item.id == justBuilt,
                  size: item.size * side,
                  child: AppIcon(
                    AppAssets.islandObject(item.id),
                    size: item.size * side,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Construction extends StatelessWidget {
  const _Construction({
    required this.animate,
    required this.size,
    required this.child,
  });

  final bool animate;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: animate ? 0 : 1, end: 1),
    duration: const Duration(milliseconds: 1100),
    child: child,
    builder: (_, t, child) {
      final drop = Curves.easeInCubic.transform((t / .4).clamp(0, 1));
      final settle = Curves.elasticOut.transform(((t - .4) / .6).clamp(0, 1));
      return CustomPaint(
        foregroundPainter: t < 1 ? _PuffPainter(t) : null,
        child: Opacity(
          opacity: (t * 6).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (drop - 1) * size * 1.6),
            child: Transform.scale(
              alignment: Alignment.bottomCenter,
              scaleY: t < .4 ? 1 : .72 + .28 * settle,
              scaleX: t < .4 ? 1 : 1.18 - .18 * settle,
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

class _PuffPainter extends CustomPainter {
  const _PuffPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final k = ((t - .4) / .6).clamp(0.0, 1.0);
    if (k == 0) return;
    final ground = Offset(size.width / 2, size.height * .9);
    for (var i = 0; i < 14; i++) {
      final angle = math.pi + i / 13 * math.pi;
      final reach =
          size.width * (.35 + (i % 3) * .16) * Curves.easeOut.transform(k);
      canvas.drawCircle(
        ground + Offset(math.cos(angle) * reach, math.sin(angle) * reach * .75),
        size.width * .05 * (1 - k),
        Paint()..color = AppColors.nuts[i % 8].withValues(alpha: 1 - k),
      );
    }
  }

  @override
  bool shouldRepaint(_PuffPainter old) => old.t != t;
}
