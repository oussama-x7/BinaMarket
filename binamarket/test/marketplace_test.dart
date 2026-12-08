import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/data/models/supplier_model.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_cubit.dart';
import 'package:binamarket/features/store/logic/store_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late StoreRepository storeRepo;

  setUp(() async {
    await DbHelper.instance.openInMemoryForTest();
    storeRepo = StoreRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('seeding runs once and creates 4 suppliers and 4 products', () async {
    final cubit = MarketplaceCubit(storeRepository: storeRepo);
    await cubit.loadCatalogue();

    expect(cubit.state.status, MarketplaceStatus.success);
    expect(cubit.state.allProducts.length, 4);
    expect(cubit.state.suppliersById.length, 4);

    // Second load does not duplicate rows
    await cubit.loadCatalogue();
    expect((await storeRepo.getAll()).length, 4);
    expect((await storeRepo.getSuppliers()).length, 4);

    await cubit.close();
  });

  test('category filter, search, and compareByName ordering work', () async {
    final cubit = MarketplaceCubit(storeRepository: storeRepo);
    await cubit.loadCatalogue();

    cubit.toggleCategory('bricks');
    expect(cubit.state.filteredProducts.length, 1);
    expect(cubit.state.filteredProducts.first.name, contains('Bricks'));

    cubit.resetFilters();
    cubit.setSearchQuery('Rebar');
    expect(cubit.state.filteredProducts.length, 1);
    expect(cubit.state.filteredProducts.first.category, 'steel');

    // Add a second supplier with a cheaper cement product to verify compareByName
    final supId = await storeRepo.insertSupplier(
      SupplierModel(
        name: 'Cheap Cement Co',
        wilayaCode: 16,
        isVerified: true,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    await storeRepo.insert(
      StoreProductModel(
        name: 'CPJ 42.5 Cement – Chlef',
        category: 'cement',
        unit: 'bag',
        price: 1100.0,
        stock: 500,
        supplierId: supId,
      ),
    );

    await cubit.compareByName('CPJ 42.5 Cement – Chlef');
    expect(cubit.state.comparedProducts.length, 2);
    expect(cubit.state.comparedProducts.first.price, 1100.0);
    expect(cubit.state.comparedProducts.last.price, 1250.0);

    await cubit.close();
  });

  test('failure path emits MarketplaceStatus.failure', () async {
    await DbHelper.instance.closeForTest();
    final cubit = MarketplaceCubit(storeRepository: _FailingStoreRepository());
    await cubit.loadCatalogue();
    expect(cubit.state.status, MarketplaceStatus.failure);
    expect(cubit.state.errorCode, MarketplaceErrorCode.unexpected);
    await cubit.close();
  });
}

class _FailingStoreRepository extends StoreRepository {
  @override
  Future<void> seedCatalogueIfEmpty() async {
    throw StateError('Simulated DB error');
  }
}
