// File: lib/theme/app_colors.dart
import 'package:flutter/material.dart';

/// Centralised palette. Widgets should read colours from
/// `Theme.of(context).colorScheme` and only use these for brand accents.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF6C4DFF);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color secondary = Color(0xFF22D3EE);
  static const Color accent = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color containerYellow = Color(0xFFFFF3B0);

  // Interview page (black + warm gold, matches AnimatedBackground)
  static const Color gold = Color(0xFFFFD98A);
  static const Color goldSoft = Color(0xFFFFE7AD);
  static const Color cream = Color(0xFFFFF1C2);
  static const Color mutedGold = Color(0xFFCFC3A3);
  static const Color interviewBlack = Color(0xFF000000);
  static const Color dialogBackground = Color(0xFF14110A);

  // Interview page: recording / end-interview reds
  static const Color red = Color(0xFFFF5A6E);
  static const Color redSoft = Color(0xFFFFB3BC); // icons/text on red glass
  static const Color redLabel = Color(0xFFFFA0AE); // "RECORDING • TAP TO SEND"
  static const Color redError = Color(0xFFFF9CA5); // inline error message

  // Light
  static const Color lightBackground = Color(0xFFF6F7FF);
  static const Color lightSurface = Colors.white;
  static const Color lightText = Color(0xFF14152B);
  static const Color lightMutedText = Color(0xFF6B7092);
  static const Color lightOutline = Color(0xFFDCDFF2);

  // Dark
  static const Color darkBackground = Color(0xFF0E0F1A);
  static const Color darkSurface = Color(0xFF181A2E);
  static const Color darkText = Color(0xFFF1F2FF);
  static const Color darkMutedText = Color(0xFF9A9EC4);
  static const Color darkOutline = Color(0xFF2E3050);
  static const Color green = Color(0xFF7BE0A4); // strengths
  static const Color orange = Color(0xFFFF9842); // areas to improve

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryBlue],
  );

  static LinearGradient backgroundGradient(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [Color(0xFF0E0F1A), Color(0xFF151733)]
          : const [Color(0xFFF6F7FF), Color(0xFFE9ECFF)],
    );
  }
}

/// Dynamic theme helper extension on BuildContext for adapting colors, cards,
/// text, and sheets to Light and Dark mode seamlessly.
extension AppThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // Text Colors
  Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  Color get textSecondary =>
      isDark ? Colors.white.withOpacity(0.70) : const Color(0xFF334155);
  Color get textMuted =>
      isDark ? Colors.white.withOpacity(0.48) : const Color(0xFF64748B);

  // Card / Glass Container Colors
  Color get cardBg =>
      isDark ? Colors.white.withOpacity(0.045) : Colors.white.withOpacity(0.3);
  Color get cardBorder =>
      isDark ? Colors.white.withOpacity(0.10) : Colors.black.withOpacity(0.08);
  Color get innerCardBg => isDark
      ? const Color(0xFF0F172A).withOpacity(0.45)
      : const Color(0xFFF1F5F9);
  Color get innerCardBorder =>
      isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06);

  // Bottom Sheet Colors
  Color get sheetBg => isDark
      ? const Color(0xFF10162A).withOpacity(0.97)
      : const Color(0xFFF1F5F9).withOpacity(0.95);
  Color get sheetBorder =>
      isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.09);

  // Divider Color
  Color get dividerColor =>
      isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);

  // Pull-to-refresh color
  Color get refreshBg =>
      isDark ? const Color(0xFF0A2550) : const Color(0xFFE2E8F0);

  // Adaptive Gold / Brand Accents (dark in light mode, soft gold in dark mode)
  Color get goldColor => isDark ? AppColors.gold : const Color(0xFFB45309);
  Color get goldSoftColor => isDark ? AppColors.goldSoft : const Color(0xFF92400E);
  Color get creamColor => isDark ? AppColors.cream : const Color(0xFF0F172A);
  Color get mutedGoldColor => isDark ? AppColors.mutedGold : const Color(0xFF78716C);

  // Low-opacity shadow for containers in light mode to provide depth and soft elevation
  List<BoxShadow> get cardShadow => isDark
      ? const <BoxShadow>[]
      : [
          BoxShadow(
            color: const Color(0xFF64748B).withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.60),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ];
}