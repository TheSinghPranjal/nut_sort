import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/art/bolt_art.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/bolt_widget.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_popup.dart';
import '../../../../shared/widgets/nut_widget.dart';
import '../../../../shared/widgets/star_row.dart';
import '../../../levels/domain/level_config.dart';
import '../providers/game_session.dart';

enum VictoryAction { next, replay, home }

Future<VictoryAction> showVictoryPopup(
  BuildContext context, {
  required LevelConfig level,
  required LevelResult result,
}) async =>
    await showGamePopup<VictoryAction>(
      context,
      dismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: VictoryPanel(level: level, result: result),
      ),
    ) ??
    VictoryAction.home;

class VictoryPanel extends StatelessWidget {
  const VictoryPanel({super.key, required this.level, required this.result});

  final LevelConfig level;
  final LevelResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reward = result.reward;
    void choose(VictoryAction a) => Navigator.of(context).pop(a);
    return GamePanel(
      key: const ValueKey('victory-popup'),
      title: l10n.victoryTitle,
      showClose: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: StarRow(earned: result.stars, size: 74, animate: true),
          ),
          const SizedBox(height: 14),
          FittedBox(fit: BoxFit.scaleDown, child: _FinishedBolts(level)),
          const SizedBox(height: 14),
          Text(
            '${l10n.levelNumber(level.id)}  ·  '
            '${l10n.moves} ${result.moves}',
            textAlign: TextAlign.center,
            style: AppText.semiBold(18, color: context.palette.secondary),
          ),
          const SizedBox(height: 12),
          if (reward.isEmpty)
            Text(
              l10n.alreadyRewarded,
              textAlign: TextAlign.center,
              style: AppText.medium(16, color: context.palette.textMuted),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Earned(AppAssets.coin, reward.coins),
                const SizedBox(width: 26),
                _Earned(AppAssets.screw, reward.screws),
              ],
            ),
          const SizedBox(height: 20),
          if (result.hasNextLevel)
            GameButton(
              key: const ValueKey('next-level'),
              label: l10n.nextLevel,
              icon: AppAssets.play,
              tone: ButtonTone.green,
              height: 60,
              onTap: () => choose(VictoryAction.next),
            )
          else
            Text(
              l10n.allLevelsDone,
              textAlign: TextAlign.center,
              style: AppText.bold(
                20,
                color: context.palette.label(AppColors.gold),
                height: 1.25,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GameButton(
                  key: const ValueKey('replay-level'),
                  label: l10n.replay,
                  icon: AppAssets.restart,
                  tone: ButtonTone.quiet,
                  height: 50,
                  fontSize: 17,
                  onTap: () => choose(VictoryAction.replay),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GameButton(
                  label: l10n.home,
                  icon: AppAssets.home,
                  tone: ButtonTone.quiet,
                  height: 50,
                  fontSize: 17,
                  onTap: () => choose(VictoryAction.home),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Earned extends StatelessWidget {
  const _Earned(this.icon, this.amount);

  final String icon;
  final int amount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, size: 36),
      const SizedBox(width: 8),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: amount.toDouble()),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Text(
          '+${v.round()}',
          style: AppText.bold(27, color: context.palette.label(AppColors.gold)),
        ),
      ),
    ],
  );
}

/// The level's finished stacks, filling nut by nut and then crowned.
class _FinishedBolts extends StatelessWidget {
  const _FinishedBolts(this.level);

  final LevelConfig level;

  static const _maxShown = 5;

  @override
  Widget build(BuildContext context) {
    final stacks = level.solvedStacks
        .where((s) => s.isNotEmpty)
        .take(_maxShown)
        .toList();
    const radius = 17.0;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1200),
        builder: (_, t, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < stacks.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _bolt(stacks[i], t, i / stacks.length * .35, radius),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bolt(List<int> stack, double t, double delay, double radius) {
    final local = ((t - delay) / .65).clamp(0.0, 1.0);
    final fill = (local / .7).clamp(0.0, 1.0) * stack.length;
    final crown = ((local - .7) / .3).clamp(0.0, 1.0);
    final count = math.min(stack.length, fill.ceil());
    return BoltWidget(
      geometry: BoltGeometry(radius: radius, capacity: stack.length),
      nuts: [for (final c in stack.take(count)) NutLook(c)],
      landing: fill == fill.floorToDouble()
          ? 0
          : (1 - (fill - fill.floor())) * .8,
      glow: crown * .8,
      glowColor: AppColors.gold,
      crown: crown,
    );
  }
}
