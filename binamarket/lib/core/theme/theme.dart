import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:binamarket/core/theme/colors.dart';

abstract final class AppTheme {
  static const List<String> _arabicFallback = [
    'Noto Sans Arabic',
    'Cairo',
    'Tahoma',
    'Arial',
    'sans-serif',
  ];

  static TextStyle? _withFallback(TextStyle? style) =>
      style?.copyWith(fontFamilyFallback: _arabicFallback);

  static ThemeData light() {
    final headline = GoogleFonts.outfitTextTheme();
    final body = GoogleFonts.hankenGroteskTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.plaster,
      colorScheme: ColorScheme.light(
        primary: AppColors.casbah,
        onPrimary: Colors.white,
        secondary: AppColors.ochre,
        onSecondary: AppColors.mineral,
        tertiary: AppColors.terracotta,
        onTertiary: Colors.white,
        surface: AppColors.plaster,
        onSurface: AppColors.onSurface,
        error: AppColors.brick,
      ),
      textTheme: TextTheme(
        displayLarge: _withFallback(headline.displayLarge),
        displayMedium: _withFallback(headline.displayMedium),
        displaySmall: _withFallback(headline.displaySmall),
        headlineLarge: _withFallback(headline.headlineLarge)?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
        headlineMedium: _withFallback(headline.headlineMedium)?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        headlineSmall: _withFallback(headline.headlineSmall)?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        titleLarge: _withFallback(headline.titleLarge)
            ?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: _withFallback(headline.titleMedium)?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        titleSmall: _withFallback(headline.titleSmall),
        bodyLarge: _withFallback(body.bodyLarge),
        bodyMedium: _withFallback(body.bodyMedium),
        bodySmall: _withFallback(body.bodySmall),
        labelLarge: _withFallback(body.labelLarge),
        labelMedium: _withFallback(body.labelMedium),
        labelSmall: _withFallback(body.labelSmall),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.plaster,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
