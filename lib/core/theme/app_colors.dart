import 'package:flutter/painting.dart';

abstract final class AppColors {
  // Background.
  static const midnight = Color(0xFF100B2B);
  static const indigo = Color(0xFF171039);
  static const violet = Color(0xFF241957);
  static const glow = Color(0xFF6A4BE0);

  // Brand.
  static const primary = Color(0xFF8062F5);
  static const primaryLight = Color(0xFFA18BFF);
  static const primaryDark = Color(0xFF5436C8);
  static const secondary = Color(0xFFC7B7FF);
  static const gold = Color(0xFFFFC947);
  static const goldDark = Color(0xFFE08A12);
  static const green = Color(0xFF4ED68A);
  static const greenDark = Color(0xFF1E9E62);
  static const danger = Color(0xFFFF5470);
  static const dangerDark = Color(0xFFC22A4C);

  // Surfaces and text.
  static const panelTop = Color(0xFF3A2A80);
  static const panelBottom = Color(0xFF231655);
  static const panelBorder = Color(0xFF7E68DC);
  static const chip = Color(0xFF2B1F63);
  static const text = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFB9ADE6);
  static const disabled = Color(0xFF57499A);

  /// Nut paint by colour id.
  static const nuts = [
    Color(0xFFF7213F), // red
    Color(0xFFFF7A12), // orange
    Color(0xFFFFC814), // yellow
    Color(0xFF22C42E), // green
    Color(0xFF1480FF), // blue
    Color(0xFF27D8E8), // cyan
    Color(0xFFFF45B5), // pink
    Color(0xFFA02BFF), // purple
    Color(0xFFF1F0FA), // pearl
  ];

  /// Coating that hides a mystery nut's colour.
  static const mystery = Color(0xFF6A5FA0);
}
