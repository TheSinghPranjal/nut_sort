import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import 'game_button.dart';

/// Opens a modal with a springy entrance.
Future<T?> showGamePopup<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: dismissible,
  barrierLabel: context.l10n.close,
  barrierColor: context.palette.barrier,
  transitionDuration: MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 280),
  pageBuilder: (context, _, _) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Material(
            type: MaterialType.transparency,
            child: builder(context),
          ),
        ),
      ),
    ),
  ),
  transitionBuilder: (_, animation, _, child) => FadeTransition(
    opacity: animation,
    child: ScaleTransition(
      scale: Tween(begin: .82, end: 1.0).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        ),
      ),
      child: child,
    ),
  ),
);

/// Rounded violet panel with a title. Long content scrolls.
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.title,
    required this.child,
    this.showClose = true,
  });

  final String title;
  final Widget child;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.panelTop, palette.panelBottom],
        ),
        border: Border.all(color: palette.panelBorder, width: 2.5),
        boxShadow: [
          const BoxShadow(color: Color(0x598062F5), blurRadius: 40),
          BoxShadow(
            color: palette.shadow,
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 4),
            child: Row(
              children: [
                if (showClose) const SizedBox(width: 40),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, style: AppText.bold(27, height: 1.4)),
                  ),
                ),
                if (showClose)
                  GameIconButton(
                    icon: AppAssets.close,
                    label: context.l10n.close,
                    size: 40,
                    onTap: () => Navigator.of(context).pop(),
                  ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for confirmation; completes with true only when confirmed.
Future<bool> confirmPopup(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  ButtonTone tone = ButtonTone.primary,
}) async =>
    await showGamePopup<bool>(
      context,
      builder: (context) => GamePanel(
        title: title,
        showClose: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.medium(17, color: context.palette.secondary),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: GameButton(
                    label: context.l10n.cancel,
                    tone: ButtonTone.quiet,
                    height: 52,
                    fontSize: 18,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GameButton(
                    label: confirmLabel,
                    tone: tone,
                    height: 52,
                    fontSize: 18,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ) ??
    false;
