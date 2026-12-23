import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/l10n/l10n.dart';
import 'app_icon.dart';

/// Three stars. With [animate], earned stars pop in one after another.
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.earned,
    required this.size,
    this.animate = false,
  });

  final int earned;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.starsLabel(earned),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            // The middle star of a large row sits a little higher.
            padding: EdgeInsets.only(
              left: size * .03,
              right: size * .03,
              bottom: animate && i == 1 ? size * .28 : 0,
            ),
            child: Stack(
              children: [
                AppIcon(AppAssets.starEmpty, size: size),
                if (i < earned)
                  animate
                      ? _PoppingStar(index: i, size: size)
                      : AppIcon(AppAssets.star, size: size),
              ],
            ),
          ),
      ],
    ),
  );
}

class _PoppingStar extends StatelessWidget {
  const _PoppingStar({required this.index, required this.size});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 480 + index * 230),
    curve: Interval(index * .24 + .1, 1, curve: Curves.elasticOut),
    builder: (_, t, child) => Transform.rotate(
      angle: (1 - t) * -.7,
      child: Transform.scale(scale: t, child: child),
    ),
    child: AppIcon(AppAssets.star, size: size),
  );
}
