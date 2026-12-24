import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/space_background.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/banner_slot.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/game_toast.dart';
import '../../../../shared/widgets/progress_track.dart';
import '../../domain/level_config.dart';
import '../../domain/level_progress.dart';
import '../difficulty_label.dart';
import '../providers/level_providers.dart';
import '../widgets/level_tile.dart';

class LevelSelectScreen extends ConsumerStatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  ConsumerState<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends ConsumerState<LevelSelectScreen> {
  static const _gap = 12.0;
  static const _headerHeight = 58.0;
  static const _side = 18.0;

  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Opens the list with the current level already in view.
  double _offsetOf(
    int levelId,
    List<(Difficulty, List<LevelConfig>)> bands,
    int columns,
    double tile,
  ) {
    var y = 0.0;
    for (final (_, levels) in bands) {
      final index = levels.indexWhere((l) => l.id == levelId);
      if (index >= 0) {
        return math.max(0, y + (index ~/ columns - 1) * (tile + _gap));
      }
      final rows = (levels.length / columns).ceil();
      y += _headerHeight + rows * tile + (rows - 1) * _gap;
    }
    return 0;
  }

  void _open(LevelConfig level, LevelProgress progress) {
    if (progress.isUnlocked(level.id)) {
      context.push('/game/${level.id}');
    } else {
      showGameToast(context, context.l10n.levelLocked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final levels = ref.watch(levelManagerProvider).levels;
    final progress = ref.watch(progressProvider);
    final bands = [
      for (final d in Difficulty.values)
        (d, levels.where((l) => l.difficulty == d).toList()),
    ];
    return Scaffold(
      body: SpaceBackground(
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(_side, 10, _side, 8),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GameIconButton(
                              icon: AppAssets.back,
                              label: l10n.back,
                              onTap: () => context.pop(),
                            ),
                            Expanded(
                              child: Text(
                                l10n.levels,
                                textAlign: TextAlign.center,
                                style: AppText.bold(28, height: 1.3),
                              ),
                            ),
                            SizedBox(
                              width: 78,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Row(
                                  children: [
                                    const AppIcon(AppAssets.star, size: 26),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${progress.totalStars}',
                                      style: AppText.bold(20),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          label: l10n.completedOf(
                            progress.completedCount,
                            levels.length,
                          ),
                          child: ProgressTrack(
                            fraction: progress.completedCount / levels.length,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final width = box.maxWidth - _side * 2;
                        final columns = (width / 76).floor().clamp(4, 8);
                        final tile = (width - _gap * (columns - 1)) / columns;
                        _scroll ??= ScrollController(
                          initialScrollOffset: _offsetOf(
                            progress.lastPlayedLevel,
                            bands,
                            columns,
                            tile,
                          ),
                        );
                        return CustomScrollView(
                          controller: _scroll,
                          slivers: [
                            for (final (difficulty, band) in bands) ...[
                              SliverToBoxAdapter(
                                child: _BandHeader(
                                  difficulty,
                                  band,
                                  progress,
                                  height: _headerHeight,
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: _side,
                                ),
                                sliver: SliverGrid.builder(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        mainAxisSpacing: _gap,
                                        crossAxisSpacing: _gap,
                                      ),
                                  itemCount: band.length,
                                  itemBuilder: (_, i) => LevelTile(
                                    key: ValueKey('level-${band[i].id}'),
                                    level: band[i],
                                    isUnlocked: progress.isUnlocked(band[i].id),
                                    isCurrent:
                                        progress.lastPlayedLevel == band[i].id,
                                    isCompleted: progress.isCompleted(
                                      band[i].id,
                                    ),
                                    stars: progress.starsOf(band[i].id),
                                    onTap: () => _open(band[i], progress),
                                  ),
                                ),
                              ),
                            ],
                            SliverToBoxAdapter(
                              child: SizedBox(
                                height:
                                    24 + MediaQuery.paddingOf(context).bottom,
                              ),
                            ),
                          ],
                        );
                      },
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

class _BandHeader extends StatelessWidget {
  const _BandHeader(
    this.difficulty,
    this.levels,
    this.progress, {
    required this.height,
  });

  final Difficulty difficulty;
  final List<LevelConfig> levels;
  final LevelProgress progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final done = levels.where((l) => progress.isCompleted(l.id)).length;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                difficulty.label(context.l10n),
                maxLines: 1,
                style: AppText.bold(
                  21,
                  color: context.palette.label(difficulty.color),
                  height: 1.3,
                ),
              ),
            ),
            Text(
              '$done / ${levels.length}',
              style: AppText.medium(16, color: context.palette.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
