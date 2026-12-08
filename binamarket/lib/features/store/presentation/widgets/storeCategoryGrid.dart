import 'package:flutter/material.dart';

import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class StoreCategoryItem {
  final String id;
  final String label;
  final String countLabel;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const StoreCategoryItem({
    required this.id,
    required this.label,
    required this.countLabel,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}

class StoreCategoryGrid extends StatelessWidget {
  final List<StoreCategoryItem> categories;
  final String? selectedCategoryId;
  final ValueChanged<String> onSelectCategory;

  const StoreCategoryGrid({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.storeMaterialCategories,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              l10n.storeTradesCount(categories.length),
              style: textTheme.labelSmall?.copyWith(
                color: const Color(0xFF825422),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final item = categories[index];
            final isSelected = item.id == selectedCategoryId;

            return GestureDetector(
              onTap: () => onSelectCategory(item.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(999),
                    bottom: Radius.circular(16),
                  ),
                  border: isSelected
                      ? Border.all(color: AppColors.casbah, width: 1.5)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: item.bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item.icon, size: 20, color: item.iconColor),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DisplayLabels.storeCategory(context, item.id),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? AppColors.casbah
                            : AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      item.countLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
