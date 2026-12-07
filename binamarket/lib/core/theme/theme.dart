import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:binamarket/core/theme/colors.dart';

abstract final class AppTheme {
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
        displayLarge: headline.displayLarge,
        displayMedium: headline.displayMedium,
        displaySmall: headline.displaySmall,
        headlineLarge: headline.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
        headlineMedium: headline.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        headlineSmall: headline.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        titleLarge: headline.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: headline.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        titleSmall: headline.titleSmall,
        bodyLarge: body.bodyLarge,
        bodyMedium: body.bodyMedium,
        bodySmall: body.bodySmall,
        labelLarge: body.labelLarge,
        labelMedium: body.labelMedium,
        labelSmall: body.labelSmall,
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
