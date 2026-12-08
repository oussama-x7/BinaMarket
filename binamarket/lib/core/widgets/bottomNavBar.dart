import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class StitchBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const StitchBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (Icons.architecture_outlined, Icons.architecture, l10n.navProject),
      (Icons.storefront_outlined, Icons.storefront, l10n.navMarket),
      (Icons.star_outline, Icons.star, l10n.navPremium),
      (Icons.person_outline, Icons.person, l10n.navProfile),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        boxShadow: [
          BoxShadow(
            color: AppColors.mineral.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final (icon, activeIcon, label) = tabs[i];
              final isSelected = i == currentIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected ? activeIcon : icon,
                        size: 24,
                        color: isSelected
                            ? AppColors.casbah
                            : AppColors.muted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 12,
                          color: isSelected
                              ? AppColors.casbah
                              : AppColors.muted,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: isSelected ? 6 : 0,
                        height: isSelected ? 6 : 0,
                        decoration: const BoxDecoration(
                          color: AppColors.terracotta,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
