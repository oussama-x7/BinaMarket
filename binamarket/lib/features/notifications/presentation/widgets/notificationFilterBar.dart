import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class NotificationFilterItem {
  final String id;
  final String label;
  final IconData? icon;
  final int? count;

  const NotificationFilterItem({
    required this.id,
    required this.label,
    this.icon,
    this.count,
  });
}

class NotificationFilterBar extends StatelessWidget {
  final List<NotificationFilterItem> filters;
  final String selectedFilterId;
  final ValueChanged<String> onSelectFilter;

  const NotificationFilterBar({
    super.key,
    required this.filters,
    required this.selectedFilterId,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter.id == selectedFilterId;

          return GestureDetector(
            onTap: () => onSelectFilter(filter.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.casbah : AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(999),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.casbah.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),

              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (filter.icon != null) ...[
                    Icon(
                      filter.icon,
                      size: 16,
                      color: isSelected ? AppColors.white : AppColors.muted,
                    ),

                    const SizedBox(width: 6),
                  ],
                  Text(
                    filter.label,
                    style: textTheme.labelMedium?.copyWith(
                      color: isSelected ? AppColors.white : AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (filter.count != null) ...[
                    const SizedBox(width: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),

                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.white.withValues(alpha: 0.2)
                            : AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),

                      child: Text(
                        '${filter.count}',
                        style: textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? AppColors.white
                              : AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
