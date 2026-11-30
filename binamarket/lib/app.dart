import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'loginScreen/screens/login.dart';
import 'loginScreen/screens/register.dart';
import 'welcomeScreen/welcome_screen.dart';
import 'createProject/create_project.dart';

/// Root widget of the BinaMarket application.
class BinaMarketApp extends StatelessWidget {
  const BinaMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BinaMarket',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: CreateProject(),
    );
  }

  ThemeData _buildTheme() {
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.textLight,
          secondary: AppColors.navy,
          onSecondary: AppColors.textLight,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerTheme: const DividerThemeData(color: AppColors.divider),
    );
  }
}
