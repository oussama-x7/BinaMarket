import 'package:equatable/equatable.dart';

import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/data/models/supplier_model.dart';

enum MarketplaceStatus { initial, loading, success, failure }

enum MarketplaceErrorCode { none, unexpected }

class MarketplaceState extends Equatable {
  final MarketplaceStatus status;
  final List<StoreProductModel> allProducts;
  final Map<int, SupplierModel> suppliersById;
  final List<StoreProductModel> comparedProducts;
  final String? selectedCategoryId;
  final String searchQuery;
  final bool sortAscending;
  final bool inStockOnly;
  final bool deliveryOnly;
  final bool verifiedOnly;
  final double minPrice;
  final double maxPrice;
  final int externalFilterVersion;
  final int syncVersion;
  final MarketplaceErrorCode errorCode;
  final String? debugError;

  const MarketplaceState({
    this.status = MarketplaceStatus.initial,
    this.allProducts = const [],
    this.suppliersById = const {},
    this.comparedProducts = const [],
    this.selectedCategoryId,
    this.searchQuery = '',
    this.sortAscending = true,
    this.inStockOnly = false,
    this.deliveryOnly = false,
    this.verifiedOnly = false,
    this.minPrice = 0,
    this.maxPrice = 200000,
    this.externalFilterVersion = 0,
    this.syncVersion = 0,
    this.errorCode = MarketplaceErrorCode.none,
    this.debugError,
  });

  int get activeFilterCount {
    int count = 0;
    if (inStockOnly) count++;
    if (deliveryOnly) count++;
    if (verifiedOnly) count++;
    if (minPrice > 0 || maxPrice < 200000) count++;
    return count;
  }

  String supplierNameFor(StoreProductModel product) {
    if (product.supplierId == null) return 'Supplier';
    return suppliersById[product.supplierId]?.name ?? 'Supplier';
  }

  bool isVerifiedFor(StoreProductModel product) {
    if (product.supplierId == null) return false;
    return suppliersById[product.supplierId]?.isVerified ?? false;
  }

  List<StoreProductModel> get filteredProducts {
    final q = searchQuery.trim().toLowerCase();
    final list = allProducts.where((p) {
      if (selectedCategoryId != null && p.category != selectedCategoryId) {
        return false;
      }
      if (q.isNotEmpty) {
        final supName = supplierNameFor(p).toLowerCase();
        if (!p.name.toLowerCase().contains(q) && !supName.contains(q)) {
          return false;
        }
      }
      if (inStockOnly && (p.stock ?? 0) <= 0) return false;
      if (deliveryOnly && !p.hasDelivery) return false;
      if (verifiedOnly && !isVerifiedFor(p)) return false;
      if (p.price < minPrice || p.price > maxPrice) return false;
      return true;
    }).toList();

    list.sort(
      (a, b) => sortAscending
          ? a.price.compareTo(b.price)
          : b.price.compareTo(a.price),
    );
    return list;
  }

  MarketplaceState copyWith({
    MarketplaceStatus? status,
    List<StoreProductModel>? allProducts,
    Map<int, SupplierModel>? suppliersById,
    List<StoreProductModel>? comparedProducts,
    String? selectedCategoryId,
    bool clearSelectedCategoryId = false,
    String? searchQuery,
    bool? sortAscending,
    bool? inStockOnly,
    bool? deliveryOnly,
    bool? verifiedOnly,
    double? minPrice,
    double? maxPrice,
    int? externalFilterVersion,
    int? syncVersion,
    MarketplaceErrorCode? errorCode,
    String? debugError,
    bool clearError = false,
  }) {
    return MarketplaceState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      suppliersById: suppliersById ?? this.suppliersById,
      comparedProducts: comparedProducts ?? this.comparedProducts,
      selectedCategoryId: clearSelectedCategoryId
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      sortAscending: sortAscending ?? this.sortAscending,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      deliveryOnly: deliveryOnly ?? this.deliveryOnly,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      externalFilterVersion:
          externalFilterVersion ?? this.externalFilterVersion,
      syncVersion: syncVersion ?? this.syncVersion,
      errorCode: clearError ? MarketplaceErrorCode.none : (errorCode ?? this.errorCode),
      debugError: clearError ? null : (debugError ?? this.debugError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        allProducts.map((p) => '${p.id}:${p.price}:${p.stock}').toList(),
        suppliersById.keys.toList(),
        comparedProducts.map((p) => p.id).toList(),
        selectedCategoryId,
        searchQuery,
        sortAscending,
        inStockOnly,
        deliveryOnly,
        verifiedOnly,
        minPrice,
        maxPrice,
        externalFilterVersion,
        syncVersion,
        errorCode,
        debugError,
      ];
}
