import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/ui_scale.dart';
import '../../../powerups/domain/power_up.dart';
import '../../../powerups/presentation/providers/power_up_providers.dart';
import '../providers/game_controller.dart';
import '../providers/game_session.dart';

/// Undo, Add Bolt and Hint, each with its remaining uses.
class PowerUpBar extends ConsumerWidget {
  const PowerUpBar({super.key, required this.levelId, required this.onUse});

  final int levelId;
  final ValueChanged<PowerUp> onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(gameControllerProvider(levelId));
    final stock = ref.watch(powerUpProvider);
    final boltLocked = levelId < GameConstants.extraBoltUnlockLevel;
    final boltUsed =
        session.puzzle.extraBoltCount >= GameConstants.maxExtraBolts;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _PowerKey(
          key: const ValueKey('undo-button'),
          icon: AppAssets.undo,
          label: l10n.undo,
          count: session.undosLeft,
          adWhenEmpty: true,
          enabled:
              session.canUndo ||
              (session.undosLeft <= 0 && !session.puzzle.isCompleted),
          onTap: () => onUse(PowerUp.undo),
        ),
        _PowerKey(
          key: const ValueKey('add-bolt-button'),
          icon: boltLocked ? AppAssets.lock : AppAssets.addBolt,
          label: l10n.addBolt,
          count: boltLocked || boltUsed ? null : stock.extraBolts,
          enabled: !boltLocked && !boltUsed,
          onTap: () => onUse(PowerUp.addBolt),
        ),
        _PowerKey(
          key: const ValueKey('hint-button'),
          icon: AppAssets.hint,
          label: l10n.hint,
          count: stock.hints,
          adWhenEmpty: true,
          enabled: session.hintStatus != HintStatus.thinking,
          isBusy: session.hintStatus == HintStatus.thinking,
          onTap: () => onUse(PowerUp.hint),
        ),
      ],
    );
  }
}

class _PowerKey extends StatelessWidget {
  const _PowerKey({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.enabled,
    required this.onTap,
    this.isBusy = false,
    this.adWhenEmpty = false,
  });

  final String icon;
  final String label;

  /// Remaining uses; zero shows a plus sign (or an ad icon, see
  /// [adWhenEmpty]), null hides the badge.
  final int? count;

  /// At zero uses, a tap plays a rewarded ad.
  final bool adWhenEmpty;
  final bool enabled;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    final showAd = adWhenEmpty && count != null && count <= 0;
    final scale = uiScaleOf(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GameKey(
          onTap: onTap,
          enabled: enabled,
          radius: 22 * scale,
          semanticLabel: count == null
              ? label
              : '$label, ${showAd ? context.l10n.watchAd : count}',
          child: SizedBox(
            width: 88 * scale,
            height: 72 * scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 34 * scale,
                  child: isBusy
                      ? const Padding(
                          padding: EdgeInsets.all(4),
                          child: CircularProgressIndicator(
                            strokeWidth: 4,
                            color: AppColors.gold,
                          ),
                        )
                      : AppIcon(icon, size: 34 * scale),
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    child: Text(
                      label,
                      style: AppText.bold(17 * scale, height: 1.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (count != null)
          Positioned(
            right: -5,
            top: -7,
            child: IgnorePointer(
              child: Container(
                constraints: BoxConstraints(
                  minWidth: 27 * scale,
                  minHeight: 27 * scale,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: count > 0 ? AppColors.gold : AppColors.green,
                  borderRadius: BorderRadius.circular(14 * scale),
                  border: Border.all(
                    color: context.palette.badgeBorder,
                    width: 2.5,
                  ),
                ),
                child: showAd
                    ? AppIcon(
                        AppAssets.ad,
                        key: const ValueKey('ad-badge'),
                        size: 18 * scale,
                      )
                    : Text(
                        count > 0 ? '$count' : '+',
                        style: AppText.bold(
                          15 * scale,
                          color: const Color(0xFF3B2306),
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
