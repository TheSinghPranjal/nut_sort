import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../domain/level_config.dart';

/// One level in the grid: locked, open, current or completed.
class LevelTile extends StatelessWidget {
  const LevelTile({
    super.key,
    required this.level,
    required this.isUnlocked,
    required this.isCurrent,
    required this.isCompleted,
    required this.stars,
    required this.onTap,
  });

  final LevelConfig level;
  final bool isUnlocked;
  final bool isCurrent;
  final bool isCompleted;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = isCurrent
        ? ButtonTone.gold
        : isUnlocked
        ? ButtonTone.primary
        : ButtonTone.quiet;
    final label = [
      l10n.levelNumber(level.id),
      if (level.isChallenge) l10n.challenge,
      if (!isUnlocked) l10n.levelLocked,
      if (isCompleted) l10n.starsLabel(stars),
    ].join(', ');
    return LayoutBuilder(
      builder: (_, box) {
        final size = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            GameKey(
              onTap: onTap,
              tone: tone,
              enabled: isUnlocked,
              radius: size * .28,
              semanticLabel: label,
              child: Center(
                child: isUnlocked
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${level.id}',
                            style: AppText.bold(
                              size * (level.id < 1000 ? .38 : .31),
                              height: 1.1,
                              color: isCurrent
                                  ? const Color(0xFF5A3208)
                                  : Colors.white,
                            ),
                          ),
                          if (isCompleted)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < 3; i++)
                                  AppIcon(
                                    i < stars
                                        ? AppAssets.star
                                        : AppAssets.starEmpty,
                                    size: size * .22,
                                  ),
                              ],
                            ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(AppAssets.lock, size: size * .30),
                          const SizedBox(height: 3),
                          Text(
                            '${level.id}',
                            style: AppText.semiBold(
                              size * .20,
                              color: context.palette.secondary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (level.isChallenge)
              Positioned(
                right: -5,
                top: -8,
                child: IgnorePointer(
                  child: AppIcon(AppAssets.challenge, size: size * .38),
                ),
              ),
          ],
        );
      },
    );
  }
}
