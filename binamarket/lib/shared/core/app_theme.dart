import 'dart:ui' show FontVariation, TextLeadingDistribution;

import 'package:flutter/material.dart';

/// Colour tokens copied 1:1 from the Tailwind config of the HTML design.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF004788);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF1F5FA8);
  static const onPrimaryContainer = Color(0xFFC5DAFF);
  static const primaryFixed = Color(0xFFD5E3FF);
  static const primaryFixedDim = Color(0xFFA7C8FF);

  static const secondary = Color(0xFF825422);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFDC083);
  static const secondaryFixed = Color(0xFFFFDCBD);
  static const onSecondaryFixed = Color(0xFF2C1600);
  static const onSecondaryFixedVariant = Color(0xFF663D0B);

  static const tertiary = Color(0xFF7E2D00);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF9F4212);
  static const tertiaryFixed = Color(0xFFFFDBCD);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);

  static const surface = Color(0xFFF8F9FF);
  static const onSurface = Color(0xFF0D1D2C);
  static const onSurfaceVariant = Color(0xFF424751);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFEEF4FF);
  static const surfaceContainer = Color(0xFFE4EFFF);
  static const surfaceContainerHigh = Color(0xFFDAEAFF);
  static const surfaceContainerHighest = Color(0xFFD4E4F9);

  static const outline = Color(0xFF727782);
  static const outlineVariant = Color(0xFFC2C6D3);

  static const inverseSurface = Color(0xFF233242);
  static const inverseOnSurface = Color(0xFFE9F1FF);

  // Fixed colours used with inline styles / opacity modifiers in the HTML.
  /// `rgb(217, 160, 102)` – inline style of the "BinaMarket Premium" badge.
  static const premiumBadge = Color(0xFFD9A066);

  /// `bg-surface/85` (header) and `bg-surface/90` (bottom nav).
  static const surface85 = Color(0xD9F8F9FF);
  static const surface90 = Color(0xE6F8F9FF);

  /// `bg-outline-variant/60` (sheet handle).
  static const outlineVariant60 = Color(0x99C2C6D3);

  /// `bg-primary-fixed/30`, `bg-surface-container-high/60`, `bg-secondary-fixed/30`.
  static const primaryFixed30 = Color(0x4DD5E3FF);
  static const surfaceContainerHigh60 = Color(0x99DAEAFF);
  static const secondaryFixed30 = Color(0x4DFFDCBD);

  /// `bg-inverse-surface/40` (order confirmation scrim).
  static const inverseSurface40 = Color(0x66233242);

  /// `text-primary` at `opacity-5` (hero watermark).
  static const primary05 = Color(0x0D004788);

  /// `text-secondary` at `opacity-35` (zig-zag separator).
  static const secondary35 = Color(0x59825422);
}

/// Radius tokens (`rounded-DEFAULT` = 1rem, `rounded-lg` = 2rem).
class AppRadius {
  AppRadius._();

  static const double md = 16;
  static const double lg = 32;
  static const double full = 9999;
}

/// Tailwind shadow presets used by the design.
class AppShadows {
  AppShadows._();

  /// `shadow-sm`
  static const sm = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// `shadow-md`
  static const md = [
    BoxShadow(
        color: Color(0x1A000000),
        offset: Offset(0, 4),
        blurRadius: 6,
        spreadRadius: -1),
    BoxShadow(
        color: Color(0x1A000000),
        offset: Offset(0, 2),
        blurRadius: 4,
        spreadRadius: -2),
  ];

  /// `shadow-xl`
  static const xl = [
    BoxShadow(
        color: Color(0x1A000000),
        offset: Offset(0, 20),
        blurRadius: 25,
        spreadRadius: -5),
    BoxShadow(
        color: Color(0x1A000000),
        offset: Offset(0, 8),
        blurRadius: 10,
        spreadRadius: -6),
  ];

  /// Header: `shadow-[0_1px_8px_rgba(0,0,0,0.04)]`
  static const header = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 8),
  ];

  /// Bottom nav: `shadow-[0_-2px_12px_rgba(27,42,58,0.06)]`
  static const bottomNav = [
    BoxShadow(color: Color(0x0F1B2A3A), offset: Offset(0, -2), blurRadius: 12),
  ];
}

/// Typography tokens (font-size / line-height / letter-spacing / weight)
/// mirrored from the Tailwind `fontSize` config. Letter-spacing in the HTML is
/// expressed in `em`, so it is multiplied by the font size here.
///
/// Both fonts are bundled as variable fonts, so the weight is also applied
/// through the `wght` axis to be pixel-exact on every platform.
class AppText {
  AppText._();

  static const String _hanken = 'HankenGrotesk';
  static const String _outfit = 'Outfit';

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    int weight, {
    double letterSpacingEm = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      letterSpacing: letterSpacingEm * size,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
  }

  /// Returns [base] with a different weight (e.g. Tailwind `font-semibold`).
  static TextStyle weight(TextStyle base, int weight) => base.copyWith(
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  static final bodyLg = _style(_hanken, 16, 24, 400);
  static final bodyMd = _style(_hanken, 14, 20, 400);
  static final bodySm = _style(_hanken, 12, 16, 400);

  static final labelLg = _style(_hanken, 14, 18, 600, letterSpacingEm: 0.01);
  static final labelMd = _style(_hanken, 12, 16, 600, letterSpacingEm: 0.02);
  static final labelSm = _style(_hanken, 10, 14, 700, letterSpacingEm: 0.04);

  static final titleMd = _style(_outfit, 15, 20, 500);
  static final headlineSm = _style(_outfit, 17, 22, 600);
  static final headlineMd =
      _style(_outfit, 20, 26, 600, letterSpacingEm: -0.01);
  static final headlineLg =
      _style(_outfit, 26, 32, 600, letterSpacingEm: -0.015);
  static final currencyStat =
      _style(_outfit, 24, 30, 700, letterSpacingEm: -0.02);
  static final displayLg =
      _style(_outfit, 32, 40, 700, letterSpacingEm: -0.02);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: Color(0xFF784C1A),
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: Color(0xFFFFCEBB),
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    // `background`/`onBackground` are required on Flutter < 3.22 and merely
    // deprecated afterwards, so they are kept for compatibility.
    // ignore: deprecated_member_use
    background: AppColors.surface,
    // ignore: deprecated_member_use
    onBackground: AppColors.onSurface,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    inverseSurface: AppColors.inverseSurface,
    onInverseSurface: AppColors.inverseOnSurface,
    inversePrimary: AppColors.primaryFixedDim,
    surfaceTint: AppColors.primaryContainer,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: 'HankenGrotesk',
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
}
