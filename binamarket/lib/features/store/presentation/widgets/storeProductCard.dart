import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class StoreProductCard extends StatelessWidget {
  final IconData productIcon;
  final Color previewBgColor;
  final Color previewIconColor;
  final String specBadge;
  final String updatedLabel;
  final String normBadge;
  final Color normBadgeBg;
  final Color normBadgeText;
  final String title;
  final String supplierName;
  final bool isVerifiedSupplier;
  final String priceText;
  final String unitText;
  final bool inStock;
  final String stockLabel;
  final String deliveryLabel;
  final VoidCallback onAddToCart;

  const StoreProductCard({
    super.key,
    required this.productIcon,
    required this.previewBgColor,
    required this.previewIconColor,
    required this.specBadge,
    required this.updatedLabel,
    required this.normBadge,
    required this.normBadgeBg,
    required this.normBadgeText,
    required this.title,
    required this.supplierName,
    required this.isVerifiedSupplier,
    required this.priceText,
    required this.unitText,
    required this.inStock,
    required this.stockLabel,
    required this.deliveryLabel,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: inStock ? 1.0 : 0.78,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product thumbnail box
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: previewBgColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          productIcon,
                          size: 38,
                          color: previewIconColor,
                        ),
                      ),
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            specBadge,
                            style: textTheme.labelSmall?.copyWith(
                              color: inStock
                                  ? AppColors.primary
                                  : AppColors.brick,
                              fontWeight: FontWeight.w700,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Product info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              updatedLabel,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: normBadgeBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              normBadge,
                              style: textTheme.labelSmall?.copyWith(
                                color: normBadgeText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              supplierName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          if (isVerifiedSupplier) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 15,
                              color: AppColors.casbah,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            priceText,
                            style: textTheme.headlineSmall?.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              unitText,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Footer stock + delivery + cart button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: inStock
                                ? AppColors.surfaceHigh
                                : AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: inStock
                                      ? const Color(0xFF825422)
                                      : AppColors.brick,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                stockLabel,
                                style: textTheme.labelSmall?.copyWith(
                                  color: inStock
                                      ? AppColors.onSurface
                                      : const Color(0xFF93000A),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            deliveryLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: inStock
                                  ? AppColors.casbah
                                  : AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: inStock ? onAddToCart : null,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: inStock
                            ? AppColors.terracotta
                            : AppColors.surfaceContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        inStock
                            ? Icons.add_shopping_cart
                            : Icons.notifications_paused,
                        size: 20,
                        color: inStock ? AppColors.white : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
