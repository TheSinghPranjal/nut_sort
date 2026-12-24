import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_popup.dart';
import '../../../../shared/widgets/game_toast.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../domain/power_up.dart';
import '../providers/power_up_providers.dart';

/// Offers one pack of [powerUp] for coins or a rewarded ad. Completes with
/// true once the player has paid; the caller then delivers the pack.
Future<bool> showPowerUpOffer(BuildContext context, PowerUp powerUp) async =>
    await showGamePopup<bool>(
      context,
      builder: (_) => _PowerUpOffer(powerUp),
    ) ??
    false;

class _PowerUpOffer extends ConsumerWidget {
  const _PowerUpOffer(this.powerUp);

  final PowerUp powerUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final (title, icon, text) = switch (powerUp) {
      PowerUp.undo => (l10n.undo, AppAssets.undo, l10n.offerUndo(powerUp.pack)),
      PowerUp.addBolt => (l10n.addBolt, AppAssets.addBolt, l10n.offerBolt),
      PowerUp.hint => (l10n.hint, AppAssets.hint, l10n.offerHint(powerUp.pack)),
    };
    final coins = ref.watch(walletProvider.select((w) => w.coins));
    final ads = ref.watch(adServiceProvider);
    return GamePanel(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AppIcon(icon, size: 84, onSurface: powerUp == PowerUp.undo),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.semiBold(18, height: 1.25),
          ),
          const SizedBox(height: 20),
          GameButton(
            key: const ValueKey('buy-with-coins'),
            label: '${powerUp.cost}',
            trailing: const AppIcon(AppAssets.coin, size: 28),
            tone: coins >= powerUp.cost ? ButtonTone.green : ButtonTone.quiet,
            onTap: () {
              if (ref.read(powerUpProvider.notifier).pay(powerUp)) {
                Navigator.of(context).pop(true);
              } else {
                showGameToast(context, l10n.notEnoughCoins);
              }
            },
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<bool>(
            valueListenable: ads.rewardedReady,
            builder: (context, ready, _) => GameButton(
              label: l10n.watchAd,
              icon: AppAssets.ad,
              tone: ready ? ButtonTone.primary : ButtonTone.quiet,
              onTap: () async {
                if (!ready) {
                  showGameToast(context, l10n.adNotReady);
                  return;
                }
                final earned = await ads.showRewarded();
                if (earned && context.mounted) Navigator.of(context).pop(true);
              },
            ),
          ),
          const SizedBox(height: 10),
          GameButton(
            label: l10n.noThanks,
            tone: ButtonTone.quiet,
            height: 48,
            fontSize: 18,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
