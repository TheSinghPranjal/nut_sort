import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/meadow_background.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/counter_chip.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/progress_track.dart';
import '../../../../shared/widgets/ui_scale.dart';
import '../../../levels/presentation/providers/level_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../../settings/presentation/widgets/settings_popup.dart';
import '../../domain/home_summary.dart';
import '../widgets/game_logo.dart';
import '../widgets/hero_bolts.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final wallet = ref.watch(walletProvider);
    final summary = HomeSummary.from(
      ref.watch(progressProvider),
      ref.watch(levelManagerProvider),
    );
    final compact = MediaQuery.sizeOf(context).height < 680;
    final scale = uiScaleOf(context);
    final smallKey = compact ? 48.0 : 56 * scale;
    return Scaffold(
      body: MeadowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CounterChip(
                          icon: AppAssets.coin,
                          value: wallet.coins,
                          height: 38 * scale,
                          semanticLabel: l10n.coinsLabel(wallet.coins),
                        ),
                        const SizedBox(width: 8),
                        CounterChip(
                          icon: AppAssets.screw,
                          value: wallet.screws,
                          height: 38 * scale,
                          semanticLabel: l10n.screwsLabel(wallet.screws),
                        ),
                        const Spacer(),
                        GameIconButton(
                          key: const ValueKey('settings-button'),
                          icon: AppAssets.settings,
                          label: l10n.settings,
                          size: 46 * scale,
                          onTap: () => showSettingsPopup(context),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 2 : 6),
                    SizedBox(
                      height: compact ? 110 : 180 * scale,
                      child: const GameLogo(),
                    ),
                    const Expanded(child: HeroBolts()),
                    _CampaignProgress(summary),
                    SizedBox(height: compact ? 10 : 16),
                    SizedBox(
                      width: double.infinity,
                      child: GameButton(
                        key: const ValueKey('continue-button'),
                        label: summary.isFirstVisit
                            ? l10n.play
                            : l10n.continueGame,
                        icon: AppAssets.play,
                        tone: ButtonTone.green,
                        height: compact ? 58 : 72 * scale,
                        radius: 60,
                        fontSize: compact ? 25 : 31 * scale,
                        onTap: () => context.push('/game/${summary.level.id}'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: GameButton(
                            key: const ValueKey('levels-button'),
                            label: l10n.levels,
                            icon: AppAssets.levels,
                            height: smallKey,
                            radius: 40,
                            fontSize: smallKey * .38,
                            onTap: () => context.push('/levels'),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: GameButton(
                            key: const ValueKey('island-button'),
                            label: l10n.island,
                            icon: AppAssets.island,
                            height: smallKey,
                            radius: 40,
                            fontSize: smallKey * .38,
                            onTap: () => context.push('/island'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CampaignProgress extends StatelessWidget {
  const _CampaignProgress(this.summary);

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scale = uiScaleOf(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 22 * scale,
        vertical: 9 * scale,
      ),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(40 * scale),
        border: Border.all(color: context.palette.chipBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Text(
            l10n.levelNumber(summary.level.id),
            style: AppText.bold(22 * scale, height: 1.2),
          ),
          SizedBox(width: 18 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.completedOf(summary.completed, summary.total),
                    maxLines: 1,
                    style: AppText.semiBold(14 * scale),
                  ),
                ),
                SizedBox(height: 4 * scale),
                ProgressTrack(fraction: summary.fraction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
