import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/space_background.dart';
import '../../../../core/audio/audio_manager.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/banner_slot.dart';
import '../../../../shared/widgets/counter_chip.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_toast.dart';
import '../../../../shared/widgets/progress_track.dart';
import '../../../levels/presentation/providers/level_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';
import '../../domain/island.dart';
import '../island_labels.dart';
import '../providers/island_providers.dart';
import '../widgets/island_scene.dart';

class IslandScreen extends ConsumerStatefulWidget {
  const IslandScreen({super.key});

  @override
  ConsumerState<IslandScreen> createState() => _IslandScreenState();
}

class _IslandScreenState extends ConsumerState<IslandScreen> {
  String? _justBuilt;

  void _build(IslandItem item) {
    final manager = ref.read(islandProvider.notifier);
    final l10n = context.l10n;
    switch (manager.check(item)) {
      case BuildCheck.ready:
        setState(() => _justBuilt = item.id);
        manager.construct(item);
        ref.read(audioManagerProvider).play(Sfx.build);
        ref.read(hapticServiceProvider).play(Haptic.medium);
      case BuildCheck.needsLevels:
        showGameToast(context, l10n.needLevels(item.levelsRequired));
      case BuildCheck.needsScrews:
        showGameToast(context, l10n.needScrews);
      case BuildCheck.alreadyBuilt:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final island = ref.watch(islandProvider);
    final screws = ref.watch(walletProvider.select((w) => w.screws));
    ref.watch(progressProvider.select((p) => p.completedCount));
    final manager = ref.read(islandProvider.notifier);
    // What can be built next comes first, finished items last.
    final items = [
      ...IslandCatalog.items.where((i) => !island.built.contains(i.id)),
      ...IslandCatalog.items.where((i) => island.built.contains(i.id)),
    ];
    return Scaffold(
      body: SpaceBackground(
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                    child: Row(
                      children: [
                        GameIconButton(
                          icon: AppAssets.back,
                          label: l10n.back,
                          onTap: () => context.pop(),
                        ),
                        Expanded(
                          child: Text(
                            l10n.island,
                            textAlign: TextAlign.center,
                            style: AppText.bold(28, height: 1.3),
                          ),
                        ),
                        CounterChip(
                          icon: AppAssets.screw,
                          value: screws,
                          semanticLabel: l10n.screwsLabel(screws),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        8,
                        18,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      children: [
                        IslandScene(built: island.built, justBuilt: _justBuilt),
                        const SizedBox(height: 10),
                        if (island.built.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              l10n.islandEmpty,
                              textAlign: TextAlign.center,
                              style: AppText.semiBold(17),
                            ),
                          ),
                        Semantics(
                          label: l10n.completedOf(
                            island.built.length,
                            IslandCatalog.items.length,
                          ),
                          child: ProgressTrack(fraction: island.fraction),
                        ),
                        const SizedBox(height: 16),
                        for (final item in items)
                          Padding(
                            key: ValueKey('item-${item.id}'),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ItemCard(
                              item: item,
                              check: manager.check(item),
                              onBuild: () => _build(item),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const BannerSlot(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.check,
    required this.onBuild,
  });

  final IslandItem item;
  final BuildCheck check;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locked = check == BuildCheck.needsLevels;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Opacity(
            opacity: locked ? .45 : 1,
            child: AppIcon(AppAssets.islandObject(item.id), size: 62),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  islandItemName(l10n, item.id),
                  style: AppText.bold(19, height: 1.2),
                ),
                if (locked) ...[
                  const SizedBox(height: 3),
                  Text(
                    l10n.needLevels(item.levelsRequired),
                    style: AppText.medium(15, color: context.palette.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          switch (check) {
            BuildCheck.alreadyBuilt => Row(
              children: [
                Text(
                  l10n.built,
                  style: AppText.semiBold(
                    16,
                    color: context.palette.label(AppColors.green),
                  ),
                ),
                const SizedBox(width: 6),
                const AppIcon(AppAssets.check, size: 20, onSurface: true),
              ],
            ),
            _ => SizedBox(
              width: 104,
              child: GameButton(
                label: '${item.cost}',
                trailing: AppIcon(
                  locked ? AppAssets.lock : AppAssets.screw,
                  size: 24,
                ),
                tone: check == BuildCheck.ready
                    ? ButtonTone.green
                    : ButtonTone.quiet,
                height: 46,
                fontSize: 19,
                onTap: onBuild,
              ),
            ),
          },
        ],
      ),
    );
  }
}
