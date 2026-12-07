import 'package:flutter/material.dart';

import 'package:binamarket/core/services/app_state.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/store/logic/storeScreenLogic.dart';
import 'package:binamarket/features/store/presentation/widgets/storeCategoryGrid.dart';
import 'package:binamarket/features/store/presentation/widgets/storeFilterSheet.dart';
import 'package:binamarket/features/store/presentation/widgets/storeProductCard.dart';

class StoreScreen extends StatefulWidget {
  final AppState? appState;

  const StoreScreen({super.key, this.appState});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  late final StoreScreenLogic _logic;
  int _lastFilterVersion = 0;

  @override
  void initState() {
    super.initState();
    _logic = StoreScreenLogic();
    widget.appState?.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    final state = widget.appState;
    if (state == null) return;
    if (state.marketFilterVersion != _lastFilterVersion) {
      _lastFilterVersion = state.marketFilterVersion;
      _logic.applyExternalTarget(
        categoryId: state.marketCategoryId,
        searchQuery: state.marketSearchQuery,
      );
    }
  }

  @override
  void dispose() {
    widget.appState?.removeListener(_onAppStateChanged);
    _logic.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StoreFilterSheet(
        initialPriceRange: _logic.priceRange,
        initialInStockOnly: _logic.inStockOnly,
        initialDeliveryToWilaya: _logic.deliveryToWilaya,
        initialVerifiedOnly: _logic.verifiedOnly,
        onReset: _logic.resetFilters,
        onApply: (range, inStock, delivery, verified) {
          _logic.applyFilters(
            priceRange: range,
            inStockOnly: inStock,
            deliveryToWilaya: delivery,
            verifiedOnly: verified,
          );
        },
      ),
    );
  }

  void _onAddToCart(StoreProduct product) {
    _logic.addToCart(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text(
            'Added ${product.title} to cart (${_logic.cartCount} items).',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _logic,
          builder: (context, _) {
            final products = _logic.filteredProducts;
            final filterCount = _logic.activeFilterCount;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Wilaya Context Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLow,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_shipping,
                            size: 18,
                            color: AppColors.casbah,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ACTIVE DELIVERY TO',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              Text(
                                'Wilaya 35 – Boumerdès (Lot B-14)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _openFilterSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Change',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.casbah,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.tune,
                                  size: 15,
                                  color: AppColors.casbah,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search Bar
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: AppColors.muted,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _logic.searchController,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurface,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Cement, bricks, steel...',
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                        if (_logic.searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: _logic.clearSearch,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceLow,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Category Tiles
                  StoreCategoryGrid(
                    categories: _logic.categories,
                    selectedCategoryId: _logic.selectedCategoryId,
                    onSelectCategory: _logic.toggleCategory,
                  ),

                  // Amazigh Zigzag Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Opacity(
                        opacity: 0.4,
                        child: CustomPaint(
                          size: const Size(160, 8),
                          painter: const _ZigzagPainter(
                            color: Color(0xFF825422),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Filter Chips Strip
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildChip(
                          textTheme,
                          bgColor: AppColors.terracotta,
                          textColor: AppColors.white,
                          icon: Icons.filter_list,
                          label: filterCount > 0
                              ? 'Filters ($filterCount)'
                              : 'Filters',
                          onTap: _openFilterSheet,
                        ),
                        const SizedBox(width: 8),
                        _buildChip(
                          textTheme,
                          bgColor: AppColors.white,
                          textColor: AppColors.onSurface,
                          icon: Icons.unfold_more,
                          label: _logic.sortAscending
                              ? 'Sort: Price ↑'
                              : 'Sort: Price ↓',
                          onTap: _logic.toggleSort,
                        ),
                        const SizedBox(width: 8),
                        _buildChip(
                          textTheme,
                          bgColor: _logic.inStockOnly
                              ? AppColors.ochreFixed
                              : AppColors.white,
                          textColor: _logic.inStockOnly
                              ? const Color(0xFF2C1600)
                              : AppColors.muted,
                          icon: Icons.check_circle,
                          label: 'In Stock',
                          onTap: _logic.toggleInStockOnly,
                        ),
                        if (_logic.selectedCategoryId != null) ...[
                          const SizedBox(width: 8),
                          _buildChip(
                            textTheme,
                            bgColor: AppColors.surfaceHigh,
                            textColor: AppColors.primary,
                            icon: Icons.close,
                            label: _logic.selectedCategoryId!.toUpperCase(),
                            onTap: () => _logic.toggleCategory(
                              _logic.selectedCategoryId!,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Product Feed or Empty State
                  if (products.isEmpty)
                    _buildEmptyState(textTheme)
                  else
                    ...products.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: StoreProductCard(
                          productIcon: p.icon,
                          previewBgColor: p.previewBgColor,
                          previewIconColor: p.previewIconColor,
                          specBadge: p.specBadge,
                          updatedLabel: p.updatedLabel,
                          normBadge: p.normBadge,
                          normBadgeBg: p.normBadgeBg,
                          normBadgeText: p.normBadgeText,
                          title: p.title,
                          supplierName: p.supplierName,
                          isVerifiedSupplier: p.isVerifiedSupplier,
                          priceText: p.formattedPrice,
                          unitText: p.unitText,
                          inStock: p.inStock,
                          stockLabel: p.stockLabel,
                          deliveryLabel: p.deliveryLabel,
                          onAddToCart: () => _onAddToCart(p),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip(
    TextTheme textTheme, {
    required Color bgColor,
    required Color textColor,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.search_off,
              size: 28,
              color: AppColors.casbah,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No matching materials found',
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.onSurface,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try expanding your delivery area or clearing active filters.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _logic.resetFilters,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Reset Filters'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.casbah,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZigzagPainter extends CustomPainter {
  final Color color;

  const _ZigzagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(0, size.height * 0.6);
    const step = 12.0;
    bool up = true;
    for (double x = step / 2; x <= size.width; x += step / 2) {
      path.lineTo(x, up ? 0 : size.height * 0.6);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ZigzagPainter oldDelegate) =>
      oldDelegate.color != color;
}
