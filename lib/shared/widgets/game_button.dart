import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import 'app_icon.dart';

enum ButtonTone {
  primary(Color(0xFFA873FF), Color(0xFF7E3DF0), Color(0xFF4F1CBE)),
  green(Color(0xFFA2EE35), Color(0xFF4FBE10), Color(0xFF2C8A08)),
  gold(Color(0xFFFFE08A), Color(0xFFFFB82E), AppColors.goldDark),
  danger(Color(0xFFFF8A9B), AppColors.danger, AppColors.dangerDark),
  quiet(Color(0xFF7440DC), Color(0xFF4C21B4), Color(0xFF2C1080));

  const ButtonTone(this.light, this.face, this.lip);

  final Color light;
  final Color face;
  final Color lip;
}

/// A chunky glossy key: the face sits on a darker lip and sinks when pressed.
class GameKey extends ConsumerStatefulWidget {
  const GameKey({
    super.key,
    required this.child,
    required this.onTap,
    this.tone = ButtonTone.primary,
    this.radius = 20,
    this.depth = 5,
    this.enabled = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final ButtonTone tone;
  final double radius;
  final double depth;

  /// A disabled key looks muted but still reports taps, so the game can
  /// explain why it is unavailable.
  final bool enabled;
  final String? semanticLabel;

  @override
  ConsumerState<GameKey> createState() => _GameKeyState();
}

class _GameKeyState extends ConsumerState<GameKey> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.enabled ? widget.tone : ButtonTone.quiet;
    final radius = BorderRadius.circular(widget.radius);
    final sink = _down ? widget.depth * .75 : 0.0;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapCancel: () => _press(false),
        onTapUp: (_) => _press(false),
        onTap: widget.onTap == null
            ? null
            : () {
                ref.read(audioManagerProvider).play(Sfx.tap);
                widget.onTap!();
              },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.lip,
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x66060316),
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 70),
            padding: EdgeInsets.only(top: sink, bottom: widget.depth - sink),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [tone.light, tone.face],
                  stops: const [0, .62],
                ),
                border: Border.all(color: const Color(0x59FFFFFF), width: 1.4),
              ),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Positioned(
                    top: 3,
                    left: widget.radius * .45,
                    right: widget.radius * .45,
                    height: widget.radius * .55,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
                    ),
                  ),
                  widget.child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide labelled button.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailing,
    this.tone = ButtonTone.primary,
    this.height = 56,
    this.fontSize = 21,
    this.radius,
  });

  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final Widget? trailing;
  final ButtonTone tone;
  final double height;
  final double fontSize;

  /// Corner radius; defaults to a soft rectangle.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final onGold = tone == ButtonTone.gold;
    return GameKey(
      onTap: onTap,
      tone: tone,
      radius: radius ?? height * .40,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    AppIcon(icon!, size: fontSize * 1.15),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    style: AppText.bold(
                      fontSize,
                      height: 1.2,
                      color: onGold ? const Color(0xFF5A3208) : Colors.white,
                      shadows: onGold
                          ? null
                          : const [
                              Shadow(
                                color: Color(0x66120A2B),
                                offset: Offset(0, 2),
                                blurRadius: 2,
                              ),
                            ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Square icon button used in headers.
class GameIconButton extends StatelessWidget {
  const GameIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 46,
    this.tone = ButtonTone.quiet,
  });

  final String icon;

  /// Spoken by screen readers.
  final String label;
  final VoidCallback onTap;
  final double size;
  final ButtonTone tone;

  @override
  Widget build(BuildContext context) => GameKey(
    onTap: onTap,
    tone: tone,
    radius: size * .34,
    depth: 4,
    semanticLabel: label,
    child: SizedBox(
      width: size,
      height: size - 2,
      child: Center(child: AppIcon(icon, size: size * .50)),
    ),
  );
}
