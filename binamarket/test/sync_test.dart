import 'dart:async' show Completer;
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/api_client.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_cubit.dart';

Map<String, dynamic> _sampleCatalogueJson({
  int version = 2,
  double cementPrice = 1350.0,
}) {
  return {
    'version': version,
    'suppliers': [
      {
        'remote_id': 'sup-1',
        'name': 'Matériaux Mitidja & Fils',
        'wilaya_code': 9,
        'phone': null,
        'rating': null,
        'is_verified': 1,
      },
      {
        'remote_id': 'sup-2',
        'name': 'Briqueterie Centrale Boumerdès',
        'wilaya_code': 35,
        'phone': null,
        'rating': null,
        'is_verified': 1,
      },
      {
        'remote_id': 'sup-3',
        'name': 'Comptoir Métallurgique El-Harrach',
        'wilaya_code': 16,
        'phone': null,
        'rating': null,
        'is_verified': 1,
      },
      {
        'remote_id': 'sup-4',
        'name': 'Carrières du Sahel',
        'wilaya_code': 42,
        'phone': null,
        'rating': null,
        'is_verified': 1,
      },
    ],
    'products': [
      {
        'remote_id': 'p1',
        'supplier_remote_id': 'sup-1',
        'name': 'CPJ 42.5 Cement – Chlef',
        'category': 'cement',
        'unit': 'bag',
        'price': cementPrice,
        'stock': 1400,
        'image_url': null,
        'spec_badge': '50 kg',
        'norm_badge': 'NA Norm',
        'updated_label': 'Updated just now',
        'delivery_label': 'Delivery available',
        'has_delivery': 1,
      },
      {
        'remote_id': 'p2',
        'supplier_remote_id': 'sup-2',
        'name': 'Red Clay Bricks (8 holes)',
        'category': 'bricks',
        'unit': 'pc',
        'price': 48.0,
        'stock': 8000,
        'image_url': null,
        'spec_badge': '20x10x6.5',
        'norm_badge': 'Boumerdès',
        'updated_label': 'Updated yesterday',
        'delivery_label': 'Delivery available',
        'has_delivery': 1,
      },
      {
        'remote_id': 'p3',
        'supplier_remote_id': 'sup-3',
        'name': 'FeE500 HA Steel Rebar (12m)',
        'category': 'steel',
        'unit': 'tonne',
        'price': 108000.0,
        'stock': 24,
        'image_url': null,
        'spec_badge': 'Ø12mm',
        'norm_badge': 'TOSYALI',
        'updated_label': 'Updated today',
        'delivery_label': 'Delivery available',
        'has_delivery': 1,
      },
      {
        'remote_id': 'p4',
        'supplier_remote_id': 'sup-4',
        'name': 'Washed River Sand 0/4',
        'category': 'cement',
        'unit': 'm³',
        'price': 2800.0,
        'stock': 0,
        'image_url': null,
        'spec_badge': '0/4 washed',
        'norm_badge': 'Quarry',
        'updated_label': 'Updated 3 days ago',
        'delivery_label': 'Site pickup only',
        'has_delivery': 0,
      },
    ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DbHelper.instance.openInMemoryForTest();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('successful catalogue sync updates prices without duplicating rows and skips unchanged version',
      () async {
    var serverVersion = 2;
    var serverPrice = 1350.0;
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/catalogue');
      return http.Response.bytes(
        utf8.encode(jsonEncode(_sampleCatalogueJson(
          version: serverVersion,
          cementPrice: serverPrice,
        ))),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'http://127.0.0.1:5000',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    final cubit = MarketplaceCubit(storeRepository: storeRepo);

    await cubit.loadCatalogue();

    final productsAfterSync = await storeRepo.getAll();
    final suppliersAfterSync = await storeRepo.getSuppliers();
    expect(suppliersAfterSync.length, 4);
    expect(productsAfterSync.length, 4);

    final cement = productsAfterSync.firstWhere((p) => p.remoteId == 'p1');
    expect(cement.price, 1350.0);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(StoreRepository.catalogueVersionPrefKey), 2);

    // Same version on server -> DB work is skipped even if payload differs
    serverPrice = 1999.0;
    final secondSync = await storeRepo.syncCatalogueFromBackend();
    expect(secondSync.status, CatalogueSyncStatus.unchanged);
    final still1350 = (await storeRepo.getAll())
        .firstWhere((p) => p.remoteId == 'p1');
    expect(still1350.price, 1350.0);

    await cubit.close();
  });

  test('offline failure leaves local data untouched and does not bump version',
      () async {
    final mockClient = MockClient((_) async {
      return http.Response('Internal Error', 500);
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'http://127.0.0.1:5000',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    final cubit = MarketplaceCubit(storeRepository: storeRepo);

    await cubit.loadCatalogue();

    final products = await storeRepo.getAll();
    expect(products.length, 4);
    final cement = products.firstWhere((p) => p.remoteId == 'p1');
    expect(cement.price, 1250.0);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(StoreRepository.catalogueVersionPrefKey), isNull);

    await cubit.close();
  });

  test('cart items keep their product links and stored unit_price after catalogue sync',
      () async {
    final apiClient = ApiClient(
      client: MockClient((_) async => http.Response.bytes(
            utf8.encode(jsonEncode(
                _sampleCatalogueJson(version: 2, cementPrice: 1400.0))),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )),
      baseUrl: 'http://127.0.0.1:5000',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    await storeRepo.seedCatalogueIfEmpty();

    final profile = await ProfileRepository().getOrCreateDefaultUser();
    final projectId = await ProjectsRepository().createProjectWithDefaultPhases(
      ProjectModel(
        userId: profile.id!,
        name: 'Sync Cart Villa',
        buildingType: 'house',
        landAreaM2: 200,
        totalBudget: 5000000,
        wilayaCode: 35,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    final deliveryRepo = DeliveryRepository(apiClient: apiClient);
    final draft = await deliveryRepo.getOrCreateDraftOrder(projectId);
    final cementBefore =
        (await storeRepo.getAll()).firstWhere((p) => p.remoteId == 'p1');
    await deliveryRepo.addOrUpdateItem(draft.id!, cementBefore.id!, 3);

    // Sync updates product price from 1250 to 1400
    final result = await storeRepo.syncCatalogueFromBackend();
    expect(result.updated, isTrue);

    final lines = await deliveryRepo.getCartLinesByOrder(draft.id!);
    expect(lines.length, 1);
    expect(lines.first.item.productId, cementBefore.id);
    // Stored unit_price in order_items stays 1250.0
    expect(lines.first.item.unitPrice, 1250.0);
  });

  test('placed order stays placed with synced = 0 on failure and syncs with client_ref on retry',
      () async {
    var shouldFail = true;
    String? capturedClientRef;

    final mockClient = MockClient((request) async {
      if (request.url.path == '/orders') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        capturedClientRef = body['client_ref'] as String?;
        if (shouldFail) {
          return http.Response('Service Unavailable', 503);
        }
        return http.Response(
          jsonEncode({'ok': true, 'remote_id': 'ord-99'}),
          201,
        );
      }
      return http.Response('Not found', 404);
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'http://127.0.0.1:5000',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    await storeRepo.seedCatalogueIfEmpty();

    final profile = await ProfileRepository().getOrCreateDefaultUser();
    final projectId = await ProjectsRepository().createProjectWithDefaultPhases(
      ProjectModel(
        userId: profile.id!,
        name: 'Order Sync Villa',
        buildingType: 'house',
        landAreaM2: 200,
        totalBudget: 5000000,
        wilayaCode: 35,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    final deliveryRepo = DeliveryRepository(apiClient: apiClient);
    final ordersCubit = OrdersCubit(
      deliveryRepository: deliveryRepo,
      locationsRepository: LocationsRepository(),
      projectId: projectId,
    );
    await ordersCubit.loadCart(defaultWilayaCode: 35);

    final cement =
        (await storeRepo.getAll()).firstWhere((p) => p.remoteId == 'p1');
    await ordersCubit.addOrUpdateItem(cement.id!, 2);
    await ordersCubit.placeOrder(paymentMethod: 'cash');

    // Allow background unawaited sync to finish failing
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final db = await DbHelper.instance.database;
    var rows = await db.query(
      DbTables.orders,
      where: "${OrderCols.projectId} = ? AND ${OrderCols.status} = 'placed'",
      whereArgs: [projectId],
    );
    expect(rows.length, 1);
    final orderId = rows.first[OrderCols.id] as int;
    expect(rows.first[OrderCols.synced], 0);
    expect(rows.first[OrderCols.remoteId], isNull);
    expect(capturedClientRef, 'local-$orderId');

    // Now backend recovers -> retryUnsyncedPlacedOrders sets synced = 1 and remote_id
    shouldFail = false;
    final retried = await deliveryRepo.retryUnsyncedPlacedOrders();
    expect(retried, 1);

    rows = await db.query(
      DbTables.orders,
      where: '${OrderCols.id} = ?',
      whereArgs: [orderId],
    );
    expect(rows.first[OrderCols.synced], 1);
    expect(rows.first[OrderCols.remoteId], 'ord-99');

    await ordersCubit.close();
  });

  test('syncIfDue enforces 60-second minimum interval unless forced', () async {
    var requestCount = 0;
    var now = DateTime(2026, 12, 9, 12, 0, 0);
    final mockClient = MockClient((request) async {
      requestCount++;
      return http.Response(
        jsonEncode(_sampleCatalogueJson(version: requestCount + 1)),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'https://example.test',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    await storeRepo.seedCatalogueIfEmpty();

    final cubit = MarketplaceCubit(
      storeRepository: storeRepo,
      clock: () => now,
    );

    // First sync runs
    await cubit.syncIfDue();
    expect(requestCount, 1);

    // 30 seconds later -> skipped
    now = now.add(const Duration(seconds: 30));
    await cubit.syncIfDue();
    expect(requestCount, 1);

    // Forced sync -> runs even within 60 seconds
    await cubit.syncIfDue(force: true);
    expect(requestCount, 2);

    // 61 seconds later -> runs again
    now = now.add(const Duration(seconds: 61));
    await cubit.syncIfDue();
    expect(requestCount, 3);

    await cubit.close();
  });

  test('syncIfDue prevents two syncs from running at once', () async {
    var requestCount = 0;
    final gate = Completer<void>();
    final mockClient = MockClient((request) async {
      requestCount++;
      await gate.future;
      return http.Response(
        jsonEncode(_sampleCatalogueJson(version: 2)),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'https://example.test',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    await storeRepo.seedCatalogueIfEmpty();

    final cubit = MarketplaceCubit(storeRepository: storeRepo);

    final first = cubit.syncIfDue();
    final second = cubit.syncIfDue();

    // Yield to let the first call reach the HTTP request
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(requestCount, 1);

    gate.complete();
    await Future.wait([first, second]);
    expect(requestCount, 1);

    await cubit.close();
  });

  test('regression: syncCatalogueFromBackend updates p1 price in place and updates version after write', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode(_sampleCatalogueJson(version: 2, cementPrice: 1300.0)),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final apiClient = ApiClient(
      client: mockClient,
      baseUrl: 'https://example.test',
    );
    final storeRepo = StoreRepository(apiClient: apiClient);
    await storeRepo.seedCatalogueIfEmpty();

    final beforeProducts = await storeRepo.getAll();
    final beforeP1 = beforeProducts.firstWhere((p) => p.remoteId == 'p1');
    expect(beforeP1.price, 1250.0);
    final originalId = beforeP1.id;

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(StoreRepository.catalogueVersionPrefKey), isNull);

    final result = await storeRepo.syncCatalogueFromBackend();
    expect(result.updated, isTrue);

    final afterProducts = await storeRepo.getAll();
    final afterP1 = afterProducts.where((p) => p.remoteId == 'p1').toList();
    expect(afterP1.length, 1);
    expect(afterP1.first.id, originalId);
    expect(afterP1.first.price, 1300.0);
    expect(prefs.getInt(StoreRepository.catalogueVersionPrefKey), 2);
  });
}
