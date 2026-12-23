import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/counter_chip.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/ui_scale.dart';
import '../../../levels/presentation/difficulty_label.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../providers/game_controller.dart';

/// Home, coins, settings and restart on top; level and move count below.
class GameHeader extends ConsumerWidget {
  const GameHeader({
    super.key,
    required this.levelId,
    required this.onHome,
    required this.onSettings,
    required this.onRestart,
  });

  final int levelId;
  final VoidCallback onHome;
  final VoidCallback onSettings;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scale = uiScaleOf(context);
    final coins = ref.watch(walletProvider.select((w) => w.coins));
    final session = ref.watch(gameControllerProvider(levelId));
    final level = session.level;
    final left = session.puzzle.movesLeft;
    return Column(
      children: [
        Row(
          children: [
            GameIconButton(
              key: const ValueKey('home-button'),
              icon: AppAssets.home,
              label: l10n.home,
              size: 46 * scale,
              onTap: onHome,
            ),
            const Spacer(),
            CounterChip(
              icon: AppAssets.coin,
              value: coins,
              height: 38 * scale,
              semanticLabel: l10n.coinsLabel(coins),
            ),
            const Spacer(),
            GameIconButton(
              key: const ValueKey('restart-button'),
              icon: AppAssets.restart,
              label: l10n.restart,
              size: 46 * scale,
              onTap: onRestart,
            ),
            const SizedBox(width: 8),
            GameIconButton(
              key: const ValueKey('settings-button'),
              icon: AppAssets.settings,
              label: l10n.settings,
              size: 46 * scale,
              onTap: onSettings,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.levelNumber(level.id),
                    maxLines: 1,
                    style: AppText.bold(28 * scale, height: 1.1),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (level.isChallenge) ...[
                        AppIcon(AppAssets.challenge, size: 17 * scale),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          level.isChallenge
                              ? l10n.challenge
                              : level.difficulty.label(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.semiBold(
                            16 * scale,
                            color: level.difficulty.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _MoveCounter(
              label: left == null ? l10n.moves : l10n.movesLeft,
              value: left ?? session.puzzle.moveCount,
              isLow: left != null && left <= 5,
            ),
          ],
        ),
      ],
    );
  }
}

class _MoveCounter extends StatelessWidget {
  const _MoveCounter({
    required this.label,
    required this.value,
    required this.isLow,
  });

  final String label;
  final int value;
  final bool isLow;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$value',
          key: const ValueKey('move-count'),
          style: AppText.bold(
            28 * uiScaleOf(context),
            height: 1.1,
            color: isLow ? AppColors.danger : context.palette.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppText.medium(
            16 * uiScaleOf(context),
            color: context.palette.textMuted,
          ),
        ),
      ],
    ),
  );
}
