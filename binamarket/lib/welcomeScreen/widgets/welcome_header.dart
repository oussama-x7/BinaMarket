import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../models/onboarding_model.dart';

const double _segmentWidth = 44;
const double _segmentHeight = 34;
const double _selectorInset = 3;
const Duration _selectorDuration = Duration(milliseconds: 280);

/// BinaMarket branding and the FR / AR / EN language selector.
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.languages,
    required this.selectedLanguage,
    required this.onLanguageSelected,
  });

  final List<AppLanguage> languages;
  final AppLanguage selectedLanguage;
  final ValueChanged<AppLanguage> onLanguageSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _BrandMark(),
          ),
        ),
        const SizedBox(width: 12),
        _LanguageSelector(
          languages: languages,
          selected: selectedLanguage,
          onSelected: onLanguageSelected,
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _BrandLogo(),
        const SizedBox(width: 10),
        // The brand name is always written left-to-right.
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Bina', style: TextStyle(color: AppColors.navy)),
              TextSpan(
                text: 'Market',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 42,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.all(Radius.circular(13)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.apartment_rounded,
                color: AppColors.textLight,
                size: 24,
              ),
            ),
          ),
          PositionedDirectional(
            top: -3,
            end: -3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.background, width: 2),
                ),
              ),
              child: SizedBox.square(dimension: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill selector with a sliding indicator. Its visual order stays the same in
/// LTR and RTL so it never jumps when the language changes.
class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({
    required this.languages,
    required this.selected,
    required this.onSelected,
  });

  final List<AppLanguage> languages;
  final AppLanguage selected;
  final ValueChanged<AppLanguage> onSelected;

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = languages.indexOf(selected);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(_segmentHeight),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(_selectorInset),
          child: SizedBox(
            width: _segmentWidth * languages.length,
            height: _segmentHeight,
            child: Stack(
              children: [
                AnimatedPositionedDirectional(
                  duration: _selectorDuration,
                  curve: Curves.easeOutCubic,
                  start: _segmentWidth * selectedIndex,
                  top: 0,
                  bottom: 0,
                  width: _segmentWidth,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.all(
                        Radius.circular(_segmentHeight),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final AppLanguage language in languages)
                      _LanguageSegment(
                        language: language,
                        isSelected: language == selected,
                        onTap: () => onSelected(language),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: language.nativeName,
      excludeSemantics: true,
      child: SizedBox(
        width: _segmentWidth,
        height: _segmentHeight,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            splashColor: AppColors.primary.withValues(alpha: 0.18),
            highlightColor: AppColors.primary.withValues(alpha: 0.08),
            onTap: onTap,
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: _selectorDuration,
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color:
                      isSelected ? AppColors.textLight : AppColors.textPrimary,
                ),
                child: Text(language.code),
              ),
            ),
          ),
        ),
      ),
    );
  }
}