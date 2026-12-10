import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/store/data/models/supplier_model.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_state.dart';

class MarketplaceCubit extends Cubit<MarketplaceState> {
  static const Duration minSyncInterval = Duration(seconds: 60);

  final StoreRepository _storeRepository;
  final DateTime Function() _clock;
  DateTime? _lastSyncAt;
  bool _isSyncing = false;

  MarketplaceCubit({
    required StoreRepository storeRepository,
    DateTime Function()? clock,
  })  : _storeRepository = storeRepository,
        _clock = clock ?? DateTime.now,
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
      emit(
        state.copyWith(
          status: MarketplaceStatus.success,
          allProducts: products,
          suppliersById: suppliersById,
        ),
      );

      await syncIfDue();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MarketplaceCubit.loadCatalogue failed: $e');
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MarketplaceStatus.failure,
          errorCode: MarketplaceErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  Future<void> syncIfDue({bool force = false}) async {
    if (_isSyncing) {
      if (kDebugMode) {
        debugPrint('MarketplaceCubit.syncIfDue skipped: sync already running');
      }
      return;
    }
    final now = _clock();
    if (!force &&
        _lastSyncAt != null &&
        now.difference(_lastSyncAt!) < minSyncInterval) {
      if (kDebugMode) {
        final elapsed = now.difference(_lastSyncAt!).inSeconds;
        debugPrint(
          'MarketplaceCubit.syncIfDue skipped: only ${elapsed}s since last sync',
        );
      }
      return;
    }

    _isSyncing = true;
    try {
      final syncResult = await _storeRepository.syncCatalogueFromBackend(
        force: force,
      );
      if (isClosed) return;
      if (syncResult.status == CatalogueSyncStatus.updated ||
          syncResult.status == CatalogueSyncStatus.unchanged) {
        _lastSyncAt = _clock();
      }
      if (syncResult.updated) {
        final refreshedProducts = await _storeRepository.getAll();
        if (isClosed) return;
        final refreshedSuppliers = await _storeRepository.getSuppliers();
        if (isClosed) return;
        final refreshedSuppliersById = <int, SupplierModel>{
          for (final s in refreshedSuppliers)
            if (s.id != null) s.id!: s,
        };
        emit(
          state.copyWith(
            status: MarketplaceStatus.success,
            allProducts: refreshedProducts,
            suppliersById: refreshedSuppliersById,
            syncVersion: state.syncVersion + 1,
          ),
        );
        if (kDebugMode) {
          debugPrint(
            'MarketplaceCubit.syncIfDue reloaded ${refreshedProducts.length} products (syncVersion=${state.syncVersion})',
          );
        }
      } else if (kDebugMode) {
        debugPrint(
          'MarketplaceCubit.syncIfDue did not reload (status=${syncResult.status})',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MarketplaceCubit.syncIfDue failed: $e');
      }
    } finally {
      _isSyncing = false;
    }
  }

  void toggleCategory(String categoryId) {
    final next = state.selectedCategoryId == categoryId ? null : categoryId;
    emit(
      state.copyWith(
        selectedCategoryId: next,
        clearSelectedCategoryId: next == null,
      ),
    );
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
    emit(
      state.copyWith(
        minPrice: minPrice,
        maxPrice: maxPrice,
        inStockOnly: inStockOnly,
        deliveryOnly: deliveryOnly,
        verifiedOnly: verifiedOnly,
      ),
    );
  }

  void resetFilters() {
    emit(
      state.copyWith(
        clearSelectedCategoryId: true,
        searchQuery: '',
        inStockOnly: false,
        deliveryOnly: false,
        verifiedOnly: false,
        minPrice: 0,
        maxPrice: 200000,
      ),
    );
  }

  void applyExternalFilter({String? categoryId, String? searchQuery}) {
    emit(
      state.copyWith(
        selectedCategoryId: categoryId,
        clearSelectedCategoryId: categoryId == null,
        searchQuery: searchQuery ?? '',
        externalFilterVersion: state.externalFilterVersion + 1,
      ),
    );
  }

  Future<void> compareByName(String name) async {
    emit(state.copyWith(status: MarketplaceStatus.loading, clearError: true));
    try {
      final results = await _storeRepository.compareByName(name);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MarketplaceStatus.success,
          comparedProducts: results,
        ),
      );
    } catch (e) {
      debugPrint('MarketplaceCubit.compareSuppliers failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MarketplaceStatus.failure,
          errorCode: MarketplaceErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }
}
