import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class PrivacyNoticeCard extends StatelessWidget {
  const PrivacyNoticeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.surfaceHigh,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user,
              size: 18,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context).personalInfoPrivacyNotice,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
