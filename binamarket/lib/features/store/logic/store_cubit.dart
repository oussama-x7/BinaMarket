import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/store/data/models/supplier_model.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_state.dart';

class MarketplaceCubit extends Cubit<MarketplaceState> {
  final StoreRepository _storeRepository;

  MarketplaceCubit({required StoreRepository storeRepository})
      : _storeRepository = storeRepository,
        super(const MarketplaceState());

  Future<void> loadCatalogue() async {
    emit(state.copyWith(status: MarketplaceStatus.loading, clearError: true));
    try {
      await _storeRepository.seedCatalogueIfEmpty();
      final products = await _storeRepository.getAll();
      final suppliers = await _storeRepository.getSuppliers();
      final suppliersById = <int, SupplierModel>{
        for (final s in suppliers)
          if (s.id != null) s.id!: s,
      };
      if (isClosed) return;
      emit(state.copyWith(
        status: MarketplaceStatus.success,
        allProducts: products,
        suppliersById: suppliersById,
      ));

      final syncResult = await _storeRepository.syncCatalogueFromBackend();
      if (isClosed) return;
      if (syncResult.updated) {
        final refreshedProducts = await _storeRepository.getAll();
        if (isClosed) return;
        final refreshedSuppliers = await _storeRepository.getSuppliers();
        if (isClosed) return;
        final refreshedSuppliersById = <int, SupplierModel>{
          for (final s in refreshedSuppliers)
            if (s.id != null) s.id!: s,
        };
        emit(state.copyWith(
          status: MarketplaceStatus.success,
          allProducts: refreshedProducts,
          suppliersById: refreshedSuppliersById,
          syncVersion: state.syncVersion + 1,
        ));
      }
    } catch (e) {
      debugPrint('MarketplaceCubit.loadCatalogue failed: $e');
      if (isClosed) return;
      emit(state.copyWith(
        status: MarketplaceStatus.failure,
        errorCode: MarketplaceErrorCode.unexpected,
        debugError: e.toString(),
      ));
    }
  }

  void toggleCategory(String categoryId) {
    final next = state.selectedCategoryId == categoryId ? null : categoryId;
    emit(state.copyWith(
      selectedCategoryId: next,
      clearSelectedCategoryId: next == null,
    ));
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    emit(state.copyWith(searchQuery: query));
  }

  void toggleSort() {
    emit(state.copyWith(sortAscending: !state.sortAscending));
  }

  void toggleInStockOnly() {
    emit(state.copyWith(inStockOnly: !state.inStockOnly));
  }

  void applyFilters({
    required double minPrice,
    required double maxPrice,
    required bool inStockOnly,
    required bool deliveryOnly,
    required bool verifiedOnly,
  }) {
    emit(state.copyWith(
      minPrice: minPrice,
      maxPrice: maxPrice,
      inStockOnly: inStockOnly,
      deliveryOnly: deliveryOnly,
      verifiedOnly: verifiedOnly,
    ));
  }

  void resetFilters() {
    emit(state.copyWith(
      clearSelectedCategoryId: true,
      searchQuery: '',
      inStockOnly: false,
      deliveryOnly: false,
      verifiedOnly: false,
      minPrice: 0,
      maxPrice: 200000,
    ));
  }

  void applyExternalFilter({String? categoryId, String? searchQuery}) {
    emit(state.copyWith(
      selectedCategoryId: categoryId,
      clearSelectedCategoryId: categoryId == null,
      searchQuery: searchQuery ?? '',
      externalFilterVersion: state.externalFilterVersion + 1,
    ));
  }

  Future<void> compareByName(String name) async {
    emit(state.copyWith(status: MarketplaceStatus.loading, clearError: true));
    try {
      final results = await _storeRepository.compareByName(name);
      if (isClosed) return;
      emit(state.copyWith(
        status: MarketplaceStatus.success,
        comparedProducts: results,
      ));
    } catch (e) {
      debugPrint('MarketplaceCubit.compareSuppliers failed: $e');
      if (isClosed) return;
      emit(state.copyWith(
        status: MarketplaceStatus.failure,
        errorCode: MarketplaceErrorCode.unexpected,
        debugError: e.toString(),
      ));
    }
  }
}
