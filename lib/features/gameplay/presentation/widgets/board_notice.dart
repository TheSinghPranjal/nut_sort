import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/ui_scale.dart';
import '../providers/game_session.dart';
import 'level_tip.dart';

/// The strip between the header and the board: tutorial tips, hint actions,
/// and what to do when the board is stuck.
class BoardNotice extends StatelessWidget {
  const BoardNotice({
    super.key,
    required this.session,
    required this.onPlayHint,
    required this.onRestart,
  });

  final GameSession session;
  final VoidCallback onPlayHint;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = session;
    final Widget? child;
    if (s.puzzle.isCompleted) {
      child = null;
    } else if (s.puzzle.isOutOfMoves) {
      child = _Problem(l10n.limitTitle, l10n.limitBody, onRestart);
    } else if (s.isStuck) {
      child = _Problem(l10n.stuckTitle, l10n.stuckBody, onRestart);
    } else if (s.hintStatus == HintStatus.shown) {
      child = GameButton(
        key: const ValueKey('play-hint'),
        label: l10n.hintPlay,
        icon: AppAssets.play,
        tone: ButtonTone.green,
        height: 46,
        fontSize: 18,
        onTap: onPlayHint,
      );
    } else if (s.hintStatus == HintStatus.deadEnd) {
      child = _Tip(l10n.hintDeadEnd, warning: true);
    } else if (s.hintStatus == HintStatus.unknown) {
      child = _Tip(l10n.hintUnknown, warning: true);
    } else {
      final tip = levelTip(l10n, s);
      child = tip == null ? null : _Tip(tip);
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: child == null
          ? const SizedBox(width: double.infinity)
          : Padding(padding: const EdgeInsets.only(top: 12), child: child),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text, {this.warning = false});

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 11 * uiScaleOf(context),
    ),
    decoration: BoxDecoration(
      color: warning ? const Color(0x40FF5470) : const Color(0xD95A25C8),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(
        color: warning ? AppColors.danger : const Color(0xFFA95CFF),
        width: 2,
      ),
    ),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.semiBold(
          17 * uiScaleOf(context),
          height: 1.25,
          color: warning
              ? (context.palette.isDark
                    ? const Color(0xFFFFC2CC)
                    : AppColors.dangerDark)
              : context.palette.text,
        ),
      ),
    ),
  );
}

class _Problem extends StatelessWidget {
  const _Problem(this.title, this.body, this.onRestart);

  final String title;
  final String body;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
    decoration: BoxDecoration(
      color: const Color(0x59FF5470),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.danger, width: 2),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.bold(19, height: 1.2)),
              const SizedBox(height: 2),
              Text(body, style: AppText.medium(15)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        GameKey(
          onTap: onRestart,
          tone: ButtonTone.danger,
          semanticLabel: context.l10n.restart,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: AppIcon(AppAssets.restart, size: 26),
          ),
        ),
      ],
    ),
  );
}
