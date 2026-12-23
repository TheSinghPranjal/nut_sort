import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';

/// Rounded progress bar.
class ProgressTrack extends StatelessWidget {
  const ProgressTrack({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 14,
    alignment: AlignmentDirectional.centerStart,
    padding: const EdgeInsets.all(2.5),
    decoration: BoxDecoration(
      color: context.palette.track,
      borderRadius: BorderRadius.circular(7),
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: fraction.clamp(0, 1)),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: v,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: const LinearGradient(
              colors: [AppColors.gold, Color(0xFFFF9E62)],
            ),
          ),
        ),
      ),
    ),
  );
}
