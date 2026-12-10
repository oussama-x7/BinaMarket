import 'dart:async' show Timer, unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/logic/storeScreenLogic.dart';
import 'package:binamarket/features/store/logic/store_cubit.dart';
import 'package:binamarket/features/store/logic/store_state.dart';
import 'package:binamarket/features/store/presentation/widgets/storeCategoryGrid.dart';
import 'package:binamarket/features/store/presentation/widgets/storeFilterSheet.dart';
import 'package:binamarket/features/store/presentation/widgets/storeProductCard.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  static final Map<int, String> _wilayaNameByCode = {
    for (final w in algeriaWilayas) int.parse(w.code): w.name,
  };

  late final TextEditingController _searchController;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<MarketplaceCubit>().state.searchQuery;
    _searchController = TextEditingController(text: initialQuery);
    _searchController.addListener(() {
      context.read<MarketplaceCubit>().setSearchQuery(_searchController.text);
    });
    _syncTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      if (mounted) {
        unawaited(context.read<MarketplaceCubit>().syncIfDue());
      }
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(MarketplaceState state) {
    final cubit = context.read<MarketplaceCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StoreFilterSheet(
        initialPriceRange: RangeValues(state.minPrice, state.maxPrice),
        initialInStockOnly: state.inStockOnly,
        initialDeliveryToWilaya: state.deliveryOnly,
        initialVerifiedOnly: state.verifiedOnly,
        onReset: cubit.resetFilters,
        onApply: (range, inStock, delivery, verified) {
          cubit.applyFilters(
            minPrice: range.start,
            maxPrice: range.end,
            inStockOnly: inStock,
            deliveryOnly: delivery,
            verifiedOnly: verified,
          );
        },
      ),
    );
  }

  Future<void> _onAddToCart(StoreProductModel product) async {
    final l10n = AppLocalizations.of(context);
    final selectedProjectId = context
        .read<ProjectsCubit>()
        .state
        .selectedProjectId;
    if (selectedProjectId == null || product.id == null) {
      _showSnackBar(l10n.storeSelectProjectFirst);
      return;
    }

    final ordersCubit = context.read<OrdersCubit>();
    final existing = ordersCubit.state.items.where(
      (i) => i.item.productId == product.id,
    );
    final nextQty = existing.isNotEmpty ? existing.first.item.quantity + 1 : 1;

    await ordersCubit.addOrUpdateItem(product.id!, nextQty);
    if (!mounted) return;
    final count = ordersCubit.state.itemCount;
    _showSnackBar(l10n.storeAddedToCart(product.name, count));
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text(message),
        ),
      );
  }

  (IconData, Color, Color) _previewStyle(StoreProductModel p) {
    return switch (p.category) {
      'bricks' => (
        Icons.grid_view,
        const Color(0xFFFFDBCD),
        AppColors.terracotta,
      ),
      'steel' => (Icons.reorder, AppColors.surfaceContainer, AppColors.primary),
      _ when p.name.toLowerCase().contains('sand') => (
        Icons.landscape,
        AppColors.ochreFixed,
        const Color(0xFF825422),
      ),
      _ => (Icons.inventory_2, AppColors.surfaceLow, AppColors.casbah),
    };
  }

  (Color, Color) _normColors(StoreProductModel p) {
    return switch (p.category) {
      'bricks' => (AppColors.ochreFixed, const Color(0xFF2C1600)),
      'steel' => (AppColors.surfaceHigh, AppColors.primary),
      _ when p.name.toLowerCase().contains('sand') => (
        AppColors.surfaceLow,
        AppColors.muted,
      ),
      _ => (AppColors.surfaceLow, AppColors.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final selectedProject = context.select(
      (ProjectsCubit c) => c.state.selectedProject,
    );
    final ordersLoading = context.select(
      (OrdersCubit c) => c.state.status == OrdersStatus.loading,
    );

    final String deliveryBannerText;
    if (selectedProject != null) {
      final wCode = (selectedProject.wilayaCode ?? 0).toString().padLeft(
        2,
        '0',
      );
      final wName =
          _wilayaNameByCode[selectedProject.wilayaCode] ?? l10n.commonAlgeria;
      deliveryBannerText = l10n.storeDeliveryBanner(
        wCode,
        wName,
        selectedProject.name,
      );
    } else {
      deliveryBannerText = l10n.storeNoProjectBanner;
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocConsumer<MarketplaceCubit, MarketplaceState>(
          listenWhen: (prev, curr) =>
              prev.externalFilterVersion != curr.externalFilterVersion ||
              (curr.status == MarketplaceStatus.failure &&
                  curr.errorCode != MarketplaceErrorCode.none &&
                  curr.errorCode != prev.errorCode),
          listener: (context, state) {
            if (_searchController.text != state.searchQuery) {
              _searchController.text = state.searchQuery;
            }
            if (state.status == MarketplaceStatus.failure &&
                state.errorCode != MarketplaceErrorCode.none) {
              _showSnackBar(l10n.errorGeneric);
            }
          },
          builder: (context, state) {
            final cubit = context.read<MarketplaceCubit>();
            final products = state.filteredProducts;
            final filterCount = state.activeFilterCount;

            if (state.status == MarketplaceStatus.loading &&
                state.allProducts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: () => cubit.syncIfDue(force: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                                  l10n.storeActiveDeliveryTo,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Text(
                                  deliveryBannerText,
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
                            onTap: () => _openFilterSheet(state),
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
                                    l10n.storeChange,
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
                              controller: _searchController,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.onSurface,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: l10n.storeSearchHint,
                                hintStyle: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                cubit.setSearchQuery('');
                              },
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
                      categories: StoreUiHelpers.categories,
                      selectedCategoryId: state.selectedCategoryId,
                      onSelectCategory: cubit.toggleCategory,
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
                                ? l10n.storeFiltersCount(filterCount)
                                : l10n.storeFilters,
                            onTap: () => _openFilterSheet(state),
                          ),
                          const SizedBox(width: 8),
                          _buildChip(
                            textTheme,
                            bgColor: AppColors.white,
                            textColor: AppColors.onSurface,
                            icon: Icons.unfold_more,
                            label: state.sortAscending
                                ? l10n.storeSortPriceAsc
                                : l10n.storeSortPriceDesc,
                            onTap: cubit.toggleSort,
                          ),
                          const SizedBox(width: 8),
                          _buildChip(
                            textTheme,
                            bgColor: state.inStockOnly
                                ? AppColors.ochreFixed
                                : AppColors.white,
                            textColor: state.inStockOnly
                                ? const Color(0xFF2C1600)
                                : AppColors.muted,
                            icon: Icons.check_circle,
                            label: l10n.storeInStock,
                            onTap: cubit.toggleInStockOnly,
                          ),
                          if (state.selectedCategoryId != null) ...[
                            const SizedBox(width: 8),
                            _buildChip(
                              textTheme,
                              bgColor: AppColors.surfaceHigh,
                              textColor: AppColors.primary,
                              icon: Icons.close,
                              label: DisplayLabels.storeCategory(
                                context,
                                state.selectedCategoryId!,
                              ),
                              onTap: () => cubit.toggleCategory(
                                state.selectedCategoryId!,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Product Feed or Empty State
                    if (products.isEmpty)
                      _buildEmptyState(textTheme, cubit)
                    else
                      ...products.map((p) {
                        final (icon, previewBg, previewIcon) = _previewStyle(p);
                        final (normBg, normText) = _normColors(p);
                        final stockCount = p.stock ?? 0;
                        final inStock = stockCount > 0;
                        final stockLabel = inStock
                            ? l10n.storeInStockCount(
                                stockCount,
                                p.unit ?? l10n.storeUnitFallback,
                              )
                            : l10n.storeTempOut;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: StoreProductCard(
                            productIcon: icon,
                            previewBgColor: previewBg,
                            previewIconColor: previewIcon,
                            specBadge: p.specBadge ?? '',
                            updatedLabel: p.updatedLabel ?? '',
                            normBadge: p.normBadge ?? '',
                            normBadgeBg: normBg,
                            normBadgeText: normText,
                            title: p.name,
                            supplierName: state.supplierNameFor(p),
                            isVerifiedSupplier: state.isVerifiedFor(p),
                            priceText: DisplayLabels.formatNumber(
                              context,
                              p.price,
                            ),
                            unitText:
                                '${l10n.currencyDa} / ${p.unit ?? l10n.storeUnitSingleFallback}',
                            inStock: inStock,
                            stockLabel: stockLabel,
                            deliveryLabel:
                                p.deliveryLabel ?? l10n.storeDeliveryAvailable,
                            onAddToCart: ordersLoading
                                ? () {}
                                : () => _onAddToCart(p),
                          ),
                        );
                      }),
                  ],
                ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            Icon(icon, size: 15, color: textColor),
            const SizedBox(width: 5),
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

  Widget _buildEmptyState(TextTheme textTheme, MarketplaceCubit cubit) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surfaceLow,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off,
              color: AppColors.casbah,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.storeEmptyTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.storeEmptySubtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              _searchController.clear();
              cubit.resetFilters();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.casbah,
              shape: const StadiumBorder(),
            ),
            child: Text(l10n.storeResetFilters),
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
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    const step = 12.0;
    final path = Path()..moveTo(0, size.height / 2);
    for (double x = 0; x + step <= size.width; x += step) {
      path.lineTo(x + step / 2, 0);
      path.lineTo(x + step, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ZigzagPainter oldDelegate) =>
      oldDelegate.color != color;
}
