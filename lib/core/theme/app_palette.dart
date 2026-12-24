import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Surface, text and chrome colours for one appearance.
///
/// Nut, bolt and button colours stay on [AppColors] so gameplay art is
/// identical in light and dark mode.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.skyTop,
    required this.skyMid,
    required this.skyBottom,
    required this.glow,
    required this.glowBlue,
    required this.glowPink,
    required this.star,
    required this.text,
    required this.textMuted,
    required this.secondary,
    required this.chip,
    required this.chipBorder,
    required this.panelTop,
    required this.panelBottom,
    required this.panelBorder,
    required this.toast,
    required this.track,
    required this.card,
    required this.barrier,
    required this.switchOff,
    required this.badgeBorder,
    required this.shadow,
  });

  final Brightness brightness;
  final Color background;
  final Color skyTop;
  final Color skyMid;
  final Color skyBottom;
  final Color glow;
  final Color glowBlue;
  final Color glowPink;
  final Color star;
  final Color text;
  final Color textMuted;
  final Color secondary;
  final Color chip;
  final Color chipBorder;
  final Color panelTop;
  final Color panelBottom;
  final Color panelBorder;
  final Color toast;
  final Color track;
  final Color card;
  final Color barrier;
  final Color switchOff;
  final Color badgeBorder;
  final Color shadow;

  /// A bright label colour, darkened in light mode until it is readable.
  Color label(Color color) =>
      isDark ? color : Color.lerp(color, const Color(0xFF1B1240), .5)!;

  bool get isDark => brightness == Brightness.dark;

  SystemUiOverlayStyle get overlayStyle =>
      (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: AppColors.midnight,
    skyTop: AppColors.indigo,
    skyMid: AppColors.violet,
    skyBottom: AppColors.midnight,
    glow: AppColors.glow,
    glowBlue: Color(0xFF3D6BFF),
    glowPink: Color(0xFFFF55A8),
    star: Colors.white,
    text: AppColors.text,
    textMuted: AppColors.textMuted,
    secondary: AppColors.secondary,
    chip: AppColors.chip,
    chipBorder: Color(0x337E68DC),
    panelTop: AppColors.panelTop,
    panelBottom: AppColors.panelBottom,
    panelBorder: AppColors.panelBorder,
    toast: Color(0xF22B1F63),
    track: Color(0xFF1B1146),
    card: Color(0x99302270),
    barrier: Color(0xB3080418),
    switchOff: Color(0xFF1B1146),
    badgeBorder: AppColors.indigo,
    shadow: Color(0x80060316),
  );

  /// Dark, tuned to sit on the vivid purple meadow picture.
  static final meadow = dark.copyWith(
    background: const Color(0xFF3412A8),
    textMuted: const Color(0xFFCDBDFF),
    chip: const Color(0xE62A1183),
    chipBorder: const Color(0xFF7A3FE0),
    track: const Color(0xFF210B6B),
    card: const Color(0xB33A1697),
    badgeBorder: const Color(0xFF2A1183),
  );

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF4F0FF),
    skyTop: Color(0xFFE8E0FF),
    skyMid: Color(0xFFF7F4FF),
    skyBottom: Color(0xFFEDE6FF),
    glow: Color(0xFFB9A6FF),
    glowBlue: Color(0xFF7EA0FF),
    glowPink: Color(0xFFFF8AC4),
    star: Color(0xFF8062F5),
    text: Color(0xFF1B1240),
    textMuted: Color(0xFF5C5288),
    secondary: Color(0xFF5436C8),
    chip: Color(0xFFFFFFFF),
    chipBorder: Color(0x557E68DC),
    panelTop: Color(0xFFF7F4FF),
    panelBottom: Color(0xFFE8E0FF),
    panelBorder: Color(0xFF8062F5),
    toast: Color(0xF2FFFFFF),
    track: Color(0xFFD9D0F5),
    card: Color(0xE6FFFFFF),
    barrier: Color(0x991B1240),
    switchOff: Color(0xFFC9C0EA),
    badgeBorder: Color(0xFFF4F0FF),
    shadow: Color(0x401B1240),
  );

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? background,
    Color? skyTop,
    Color? skyMid,
    Color? skyBottom,
    Color? glow,
    Color? glowBlue,
    Color? glowPink,
    Color? star,
    Color? text,
    Color? textMuted,
    Color? secondary,
    Color? chip,
    Color? chipBorder,
    Color? panelTop,
    Color? panelBottom,
    Color? panelBorder,
    Color? toast,
    Color? track,
    Color? card,
    Color? barrier,
    Color? switchOff,
    Color? badgeBorder,
    Color? shadow,
  }) => AppPalette(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    skyTop: skyTop ?? this.skyTop,
    skyMid: skyMid ?? this.skyMid,
    skyBottom: skyBottom ?? this.skyBottom,
    glow: glow ?? this.glow,
    glowBlue: glowBlue ?? this.glowBlue,
    glowPink: glowPink ?? this.glowPink,
    star: star ?? this.star,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    secondary: secondary ?? this.secondary,
    chip: chip ?? this.chip,
    chipBorder: chipBorder ?? this.chipBorder,
    panelTop: panelTop ?? this.panelTop,
    panelBottom: panelBottom ?? this.panelBottom,
    panelBorder: panelBorder ?? this.panelBorder,
    toast: toast ?? this.toast,
    track: track ?? this.track,
    card: card ?? this.card,
    barrier: barrier ?? this.barrier,
    switchOff: switchOff ?? this.switchOff,
    badgeBorder: badgeBorder ?? this.badgeBorder,
    shadow: shadow ?? this.shadow,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < .5 ? brightness : other.brightness,
      background: mix(background, other.background),
      skyTop: mix(skyTop, other.skyTop),
      skyMid: mix(skyMid, other.skyMid),
      skyBottom: mix(skyBottom, other.skyBottom),
      glow: mix(glow, other.glow),
      glowBlue: mix(glowBlue, other.glowBlue),
      glowPink: mix(glowPink, other.glowPink),
      star: mix(star, other.star),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      secondary: mix(secondary, other.secondary),
      chip: mix(chip, other.chip),
      chipBorder: mix(chipBorder, other.chipBorder),
      panelTop: mix(panelTop, other.panelTop),
      panelBottom: mix(panelBottom, other.panelBottom),
      panelBorder: mix(panelBorder, other.panelBorder),
      toast: mix(toast, other.toast),
      track: mix(track, other.track),
      card: mix(card, other.card),
      barrier: mix(barrier, other.barrier),
      switchOff: mix(switchOff, other.switchOff),
      badgeBorder: mix(badgeBorder, other.badgeBorder),
      shadow: mix(shadow, other.shadow),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
