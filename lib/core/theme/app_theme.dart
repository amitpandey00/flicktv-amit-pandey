import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

abstract class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.greenPrimary,
        surface: AppColors.cardBackground,
      ),
      textTheme: _textTheme(base.textTheme),
    );
  }

  /// Typography taken from the reference implementation. Default Material
  /// (Roboto) family — kept in one place so a branded font can be slotted in.
  static TextTheme _textTheme(TextTheme base) {
    return base.copyWith(
      // "MONEY" wordmark
      displaySmall: const TextStyle(
        fontSize: 44,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimary,
        letterSpacing: 7,
        height: 1.0,
      ),
      // "blinkit" eyebrow
      titleSmall: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.0,
      ),
      // Card / tile titles
      titleMedium: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
      ),
      // Card / tile body
      bodyMedium: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.35,
      ),
    );
  }
}
