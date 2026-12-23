import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_palette.dart';

ThemeData buildAppTheme([AppPalette palette = AppPalette.dark]) {
  final dark = palette.isDark;
  final base = ThemeData(
    brightness: palette.brightness,
    colorScheme: dark
        ? const ColorScheme.dark(
            primary: AppColors.primary,
            secondary: AppColors.gold,
            surface: AppColors.indigo,
          )
        : ColorScheme.light(
            primary: AppColors.primary,
            secondary: AppColors.gold,
            surface: palette.panelTop,
            onSurface: palette.text,
          ),
    scaffoldBackgroundColor: palette.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [palette],
  );
  return base.copyWith(
    textTheme: GoogleFonts.fredokaTextTheme(
      base.textTheme,
    ).apply(bodyColor: palette.text, displayColor: palette.text),
  );
}

ThemeData buildLightTheme() => buildAppTheme(AppPalette.light);

ThemeData buildDarkTheme() => buildAppTheme(AppPalette.dark);
