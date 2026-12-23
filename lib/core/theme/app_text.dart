import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography: Fredoka, bundled in assets/google_fonts so it works offline.
///
/// When [color] is omitted the style inherits from [DefaultTextStyle], which
/// follows the active light or dark palette.
abstract final class AppText {
  static TextStyle medium(double size, {Color? color, double height = 1.25}) =>
      _style(size, FontWeight.w500, color, height);

  static TextStyle semiBold(
    double size, {
    Color? color,
    double height = 1.15,
  }) => _style(size, FontWeight.w600, color, height);

  static TextStyle bold(
    double size, {
    Color? color,
    double height = 1,
    List<Shadow>? shadows,
  }) => _style(size, FontWeight.w700, color, height, shadows);

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color? color,
    double height, [
    List<Shadow>? shadows,
  ]) => GoogleFonts.fredoka(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    shadows: shadows,
  );

  /// Loads every weight up front, so no text flashes in a fallback font.
  static Future<void> preload() {
    GoogleFonts.config.allowRuntimeFetching = false;
    return GoogleFonts.pendingFonts([medium(12), semiBold(12), bold(12)]);
  }
}
