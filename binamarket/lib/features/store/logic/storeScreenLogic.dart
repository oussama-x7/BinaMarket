import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/store/presentation/widgets/storeCategoryGrid.dart';

class StoreProduct {
  final String id;
  final String categoryId;
  final IconData icon;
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
  final int priceDa;
  final String unitText;
  final bool inStock;
  final String stockLabel;
  final bool hasDelivery;
  final String deliveryLabel;

  const StoreProduct({
    required this.id,
    required this.categoryId,
    required this.icon,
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
    required this.priceDa,
    required this.unitText,
    required this.inStock,
    required this.stockLabel,
    required this.hasDelivery,
    required this.deliveryLabel,
  });

  String get formattedPrice {
    final s = priceDa.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class StoreScreenLogic extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  String? _selectedCategoryId;
  bool _sortAscending = true;
  bool _inStockOnly = false;
  bool _deliveryToWilaya = false;
  bool _verifiedOnly = false;
  RangeValues _priceRange = const RangeValues(0, 200000);
  int _cartCount = 0;

  StoreScreenLogic() {
    searchController.addListener(notifyListeners);
  }

  final List<StoreCategoryItem> categories = const [
    StoreCategoryItem(
      id: 'cement',
      label: 'Cement',
      countLabel: '32 refs',
      icon: Icons.inventory_2,
      iconColor: AppColors.casbah,
      bgColor: AppColors.surfaceHigh,
    ),
    StoreCategoryItem(
      id: 'bricks',
      label: 'Bricks',
      countLabel: '18 refs',
      icon: Icons.grid_view,
      iconColor: Color(0xFF825422),
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'steel',
      label: 'Steel',
      countLabel: '45 refs',
      icon: Icons.format_align_justify,
      iconColor: AppColors.primary,
      bgColor: AppColors.surfaceContainer,
    ),
    StoreCategoryItem(
      id: 'tiles',
      label: 'Tiles',
      countLabel: '74 refs',
      icon: Icons.auto_awesome_mosaic,
      iconColor: AppColors.ochre,
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'paint',
      label: 'Paint',
      countLabel: '29 refs',
      icon: Icons.format_paint,
      iconColor: AppColors.casbah,
      bgColor: AppColors.surfaceHigh,
    ),
    StoreCategoryItem(
      id: 'plumbing',
      label: 'Plumbing',
      countLabel: '61 refs',
      icon: Icons.plumbing,
      iconColor: AppColors.primary,
      bgColor: AppColors.surfaceContainer,
    ),
    StoreCategoryItem(
      id: 'electrical',
      label: 'Electrical',
      countLabel: '88 refs',
      icon: Icons.bolt,
      iconColor: Color(0xFF825422),
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'tools',
      label: 'Tools',
      countLabel: '50 refs',
      icon: Icons.construction,
      iconColor: AppColors.terracotta,
      bgColor: Color(0xFFFFDBCD),
    ),
  ];

  final List<StoreProduct> _allProducts = const [
    StoreProduct(
      id: 'p1',
      categoryId: 'cement',
      icon: Icons.inventory_2,
      previewBgColor: AppColors.surfaceLow,
      previewIconColor: AppColors.casbah,
      specBadge: '50 kg',
      updatedLabel: 'Updated 2 days ago',
      normBadge: 'NA Norm',
      normBadgeBg: AppColors.surfaceLow,
      normBadgeText: AppColors.primary,
      title: 'CPJ 42.5 Cement – Chlef',
      supplierName: 'Matériaux Mitidja & Fils',
      isVerifiedSupplier: true,
      priceDa: 1250,
      unitText: 'DA / bag',
      inStock: true,
      stockLabel: 'In stock (1,400 bags)',
      hasDelivery: true,
      deliveryLabel: 'Delivery available',
    ),
    StoreProduct(
      id: 'p2',
      categoryId: 'bricks',
      icon: Icons.grid_view,
      previewBgColor: Color(0xFFFFDBCD),
      previewIconColor: AppColors.terracotta,
      specBadge: '20x10x6.5',
      updatedLabel: 'Updated yesterday',
      normBadge: 'Boumerdès',
      normBadgeBg: AppColors.ochreFixed,
      normBadgeText: Color(0xFF2C1600),
      title: 'Red Clay Bricks (8 holes)',
      supplierName: 'Briqueterie Centrale Boumerdès',
      isVerifiedSupplier: true,
      priceDa: 48,
      unitText: 'DA / pc',
      inStock: true,
      stockLabel: 'In stock (8,000 pcs)',
      hasDelivery: true,
      deliveryLabel: 'Delivery available',
    ),
    StoreProduct(
      id: 'p3',
      categoryId: 'steel',
      icon: Icons.reorder,
      previewBgColor: AppColors.surfaceContainer,
      previewIconColor: AppColors.primary,
      specBadge: 'Ø12mm',
      updatedLabel: 'Updated today',
      normBadge: 'TOSYALI',
      normBadgeBg: AppColors.surfaceHigh,
      normBadgeText: AppColors.primary,
      title: 'FeE500 HA Steel Rebar (12m)',
      supplierName: 'Comptoir Métallurgique El-Harrach',
      isVerifiedSupplier: true,
      priceDa: 108000,
      unitText: 'DA / tonne',
      inStock: true,
      stockLabel: 'In stock (24 t)',
      hasDelivery: true,
      deliveryLabel: 'Delivery available',
    ),
    StoreProduct(
      id: 'p4',
      categoryId: 'cement',
      icon: Icons.landscape,
      previewBgColor: AppColors.ochreFixed,
      previewIconColor: Color(0xFF825422),
      specBadge: '0/4 washed',
      updatedLabel: 'Updated 3 days ago',
      normBadge: 'Quarry',
      normBadgeBg: AppColors.surfaceLow,
      normBadgeText: AppColors.muted,
      title: 'Washed River Sand 0/4',
      supplierName: 'Carrières du Sahel',
      isVerifiedSupplier: true,
      priceDa: 2800,
      unitText: 'DA / m³',
      inStock: false,
      stockLabel: 'Temporarily out',
      hasDelivery: false,
      deliveryLabel: 'Site pickup only',
    ),
  ];

  String? get selectedCategoryId => _selectedCategoryId;
  bool get sortAscending => _sortAscending;
  bool get inStockOnly => _inStockOnly;
  bool get deliveryToWilaya => _deliveryToWilaya;
  bool get verifiedOnly => _verifiedOnly;
  RangeValues get priceRange => _priceRange;
  int get cartCount => _cartCount;

  int get activeFilterCount {
    int count = 0;
    if (_inStockOnly) count++;
    if (_deliveryToWilaya) count++;
    if (_verifiedOnly) count++;
    if (_priceRange.start > 0 || _priceRange.end < 200000) count++;
    return count;
  }

  List<StoreProduct> get filteredProducts {
    final query = searchController.text.trim().toLowerCase();

    final list = _allProducts.where((p) {
      if (_selectedCategoryId != null && p.categoryId != _selectedCategoryId) {
        return false;
      }
      if (query.isNotEmpty &&
          !p.title.toLowerCase().contains(query) &&
          !p.supplierName.toLowerCase().contains(query)) {
        return false;
      }
      if (_inStockOnly && !p.inStock) return false;
      if (_deliveryToWilaya && !p.hasDelivery) return false;
      if (_verifiedOnly && !p.isVerifiedSupplier) return false;
      if (p.priceDa < _priceRange.start || p.priceDa > _priceRange.end) {
        return false;
      }
      return true;
    }).toList();

    list.sort(
      (a, b) => _sortAscending
          ? a.priceDa.compareTo(b.priceDa)
          : b.priceDa.compareTo(a.priceDa),
    );
    return list;
  }

  void toggleCategory(String id) {
    _selectedCategoryId = (_selectedCategoryId == id) ? null : id;
    notifyListeners();
  }

  void toggleSort() {
    _sortAscending = !_sortAscending;
    notifyListeners();
  }

  void toggleInStockOnly() {
    _inStockOnly = !_inStockOnly;
    notifyListeners();
  }

  void applyFilters({
    required RangeValues priceRange,
    required bool inStockOnly,
    required bool deliveryToWilaya,
    required bool verifiedOnly,
  }) {
    _priceRange = priceRange;
    _inStockOnly = inStockOnly;
    _deliveryToWilaya = deliveryToWilaya;
    _verifiedOnly = verifiedOnly;
    notifyListeners();
  }

  void resetFilters() {
    searchController.clear();
    _selectedCategoryId = null;
    _inStockOnly = false;
    _deliveryToWilaya = false;
    _verifiedOnly = false;
    _priceRange = const RangeValues(0, 200000);
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
  }

  void applyExternalTarget({String? categoryId, String? searchQuery}) {
    _selectedCategoryId = categoryId;
    searchController.text = searchQuery ?? '';
    notifyListeners();
  }

  void addToCart(StoreProduct product) {
    _cartCount++;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
