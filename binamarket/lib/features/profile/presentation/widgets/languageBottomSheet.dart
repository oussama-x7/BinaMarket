import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class Languagebottomsheet extends StatefulWidget {
  const Languagebottomsheet({super.key});

  @override
  State<Languagebottomsheet> createState() => _LanguageBottomSheetState();
}

class _LanguageBottomSheetState extends State<Languagebottomsheet> {
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<LocaleCubit>().state.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),

      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.langChooseTitle,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        color: AppColors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      l10n.langChooseSubtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),

                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _LanguageOption(
              label: 'English',
              subtitle: l10n.langEnglishSubtitle,
              code: 'en',
              isSelected: _selectedLanguage == 'en',
              onTap: () => setState(() => _selectedLanguage = 'en'),
            ),

            const SizedBox(height: 20),

            _LanguageOption(
              label: "Français",
              subtitle: l10n.langFrenchSubtitle,
              code: 'fr',
              isSelected: _selectedLanguage == 'fr',
              onTap: () => setState(() => _selectedLanguage = 'fr'),
            ),

            const SizedBox(height: 20),

            _LanguageOption(
              label: "العربية (Algeria)",
              subtitle: l10n.langArabicSubtitle,
              code: 'ar',
              isSelected: _selectedLanguage == 'ar',
              onTap: () => setState(() => _selectedLanguage = 'ar'),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  context.read<LocaleCubit>().setLocale(_selectedLanguage);
                  Navigator.pop(context);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.casbah,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),

                child: Text(
                  l10n.langApplyChanges,
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final String subtitle;
  final String code;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    super.key,
    required this.label,
    required this.subtitle,
    required this.code,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0XFFFFDBCD) : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: isSelected ? const Color(0xFF360F00) : AppColors.outline,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 16,
                      color: isSelected
                          ? const Color(0xFF360F00)
                          : AppColors.onSurface,
                    ),
                  ),

                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? const Color(0xFF360F00)
                          : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                ),

                child: Text(
                  AppLocalizations.of(context).langActive,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.terracottaDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              Text(
                code.toUpperCase(),
                style: textTheme.labelMedium?.copyWith(color: AppColors.muted),
              ),
          ],
        ),
      ),
    );
  }
}

// how to open the file later form the ProfileScreen

/* showModalBottomSheet( 
context : context,
isScrollControlled : true, 
backgroundColor: Colors.transparent,
builder: (_) => LanguageBottomSheet(
  currentLanguage: _logic.selectedLanguage,
  onLanguageChanged: _logic.setLanguage,  
),
); */
