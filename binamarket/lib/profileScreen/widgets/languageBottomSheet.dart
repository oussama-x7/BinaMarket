import 'package:flutter/material.dart';

import '../../theme/colors.dart';

class Languagebottomsheet extends StatefulWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageChanged;

  const Languagebottomsheet({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
  });

  @override
  State<Languagebottomsheet> createState() => _LanguageBottomSheetState();
}

class _LanguageBottomSheetState extends State<Languagebottomsheet> {
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.currentLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
                      'Choose Language',
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        color: AppColors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'Select the display language',
                      style: textTheme.bodySmall?.copyWith(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
