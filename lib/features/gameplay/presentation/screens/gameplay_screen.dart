import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/meadow_background.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/game_popup.dart';
import '../../../../shared/widgets/game_toast.dart';
import '../../../powerups/domain/power_up.dart';
import '../../../powerups/presentation/providers/power_up_providers.dart';
import '../../../powerups/presentation/widgets/power_up_offer.dart';
import '../../../settings/presentation/widgets/settings_popup.dart';
import '../providers/game_controller.dart';
import '../widgets/board_notice.dart';
import '../widgets/game_board.dart';
import '../widgets/game_header.dart';
import '../widgets/power_up_bar.dart';
import '../widgets/victory_popup.dart';

/// Assembles the gameplay widgets and handles navigation and popups.
class GameplayScreen extends ConsumerStatefulWidget {
  const GameplayScreen({super.key, required this.levelId});

  final int levelId;

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen> {
  final _confetti = ConfettiController(
    duration: const Duration(milliseconds: 900),
  );

  bool _gettingMore = false;

  GameController get _controller =>
      ref.read(gameControllerProvider(widget.levelId).notifier);

  @override
  void initState() {
    super.initState();
    // Providers must not change while the tree is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.open();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _celebrate() async {
    ref.read(adServiceProvider).levelFinished();
    if (!MediaQuery.disableAnimationsOf(context)) _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final session = ref.read(gameControllerProvider(widget.levelId));
    final result = session.result;
    if (result == null) return; // replayed meanwhile
    final action = await showVictoryPopup(
      context,
      level: session.level,
      result: result,
    );
    if (!mounted) return;
    switch (action) {
      case VictoryAction.next:
        await ref.read(adServiceProvider).maybeShowInterstitial();
        if (mounted) context.pushReplacement('/game/${widget.levelId + 1}');
      case VictoryAction.replay:
        _controller.replay();
      case VictoryAction.home:
        context.go('/');
    }
  }

  Future<void> _openSettings() async {
    _controller.setPaused(true);
    await showSettingsPopup(context);
    if (mounted) _controller.setPaused(false);
  }

  Future<void> _restart() async {
    final puzzle = ref.read(gameControllerProvider(widget.levelId)).puzzle;
    if (puzzle.moveCount == 0 || puzzle.isCompleted) return;
    final l10n = context.l10n;
    final ok = await confirmPopup(
      context,
      title: l10n.restart,
      message: l10n.restartBody,
      confirmLabel: l10n.restart,
    );
    if (ok && mounted) _controller.restart();
  }

  Future<void> _use(PowerUp powerUp) async {
    final outcome = switch (powerUp) {
      PowerUp.undo => _controller.undo(),
      PowerUp.addBolt => _controller.addBolt(),
      PowerUp.hint => await _controller.requestHint(),
    };
    if (!mounted) return;
    final l10n = context.l10n;
    switch (outcome) {
      case PowerUpOutcome.applied || PowerUpOutcome.busy:
        break;
      case PowerUpOutcome.nothingToUndo:
        showGameToast(context, l10n.nothingToUndo);
      case PowerUpOutcome.limitReached:
        showGameToast(context, l10n.boltLimit);
      case PowerUpOutcome.lockedUntilLevel:
        showGameToast(
          context,
          l10n.unlocksAt(GameConstants.extraBoltUnlockLevel),
        );
      case PowerUpOutcome.needsMore:
        await _getMore(powerUp);
    }
  }

  /// Undo and Hint play a rewarded ad directly. Without a loaded ad (offline,
  /// say) they fall back to the offer popup, where coins still work.
  Future<void> _getMore(PowerUp powerUp) async {
    if (_gettingMore) return;
    _gettingMore = true;
    try {
      final ads = ref.read(adServiceProvider);
      final earned = powerUp != PowerUp.addBolt && ads.rewardedReady.value
          ? await ads.showRewarded()
          : await showPowerUpOffer(context, powerUp);
      if (!earned || !mounted) return;
      switch (powerUp) {
        case PowerUp.undo:
          _controller.grantUndos(powerUp.pack);
        case PowerUp.hint:
          ref.read(powerUpProvider.notifier).grant(powerUp);
        case PowerUp.addBolt:
          ref.read(powerUpProvider.notifier).grant(powerUp);
          _controller.addBolt(); // use it straight away, as intended
      }
    } finally {
      _gettingMore = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = gameControllerProvider(widget.levelId);
    ref.listen(provider.select((s) => s.resultReady), (_, ready) {
      if (ready) _celebrate();
    });
    return Scaffold(
      body: MeadowBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  // Keeps controls within reach on tablets.
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Column(
                      children: [
                        GameHeader(
                          levelId: widget.levelId,
                          onHome: () => context.go('/'),
                          onSettings: _openSettings,
                          onRestart: _restart,
                        ),
                        Consumer(
                          builder: (_, ref, _) => BoardNotice(
                            session: ref.watch(provider),
                            onPlayHint: _controller.playHint,
                            onRestart: _controller.restart,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(child: GameBoard(levelId: widget.levelId)),
                        const SizedBox(height: 20),
                        PowerUpBar(levelId: widget.levelId, onUse: _use),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, -.35),
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 16,
                maxBlastForce: 24,
                minBlastForce: 8,
                gravity: .22,
                colors: AppColors.nuts,
                createParticlePath: _hexagon,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Path _hexagon(Size size) {
    final r = size.shortestSide * .55;
    return Path()..addPolygon([
      for (var i = 0; i < 6; i++)
        Offset(
          r + r * math.cos(i * math.pi / 3),
          r + r * math.sin(i * math.pi / 3),
        ),
    ], true);
  }
}
