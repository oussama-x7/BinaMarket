import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late DeliveryRepository deliveryRepo;
  late LocationsRepository locationsRepo;
  late StoreRepository storeRepo;
  late ProjectsRepository projectsRepo;
  late ProfileRepository profileRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DbHelper.instance.openInMemoryForTest();
    locationsRepo = LocationsRepository();
    deliveryRepo = DeliveryRepository(locationsRepository: locationsRepo);
    storeRepo = StoreRepository();
    projectsRepo = ProjectsRepository();
    profileRepo = ProfileRepository();
    await storeRepo.seedCatalogueIfEmpty();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test(
      'addOrUpdateItem upserts quantity, freezes unit_price, removes item, and enforces unique draft',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Orders Test',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 200,
      totalBudget: 6000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final ordersCubit = OrdersCubit(
      deliveryRepository: deliveryRepo,
      locationsRepository: locationsRepo,
      projectId: projectId,
    );
    await ordersCubit.loadCart(defaultWilayaCode: 35);
    final draftId = ordersCubit.state.draftOrder!.id!;

    final products = await storeRepo.getAll();
    final cement = products.firstWhere((p) => p.name.contains('Cement'));

    // Add same product twice -> updates quantity
    await ordersCubit.addOrUpdateItem(cement.id!, 5);
    await ordersCubit.addOrUpdateItem(cement.id!, 12);
    expect(ordersCubit.state.items.length, 1);
    expect(ordersCubit.state.items.first.item.quantity, 12);
    expect(ordersCubit.state.items.first.item.unitPrice, 1250.0);

    // Change product price -> existing item's unit_price remains 1250.0
    await storeRepo.update(cement.copyWith(price: 1500.0));
    await ordersCubit.loadCart(defaultWilayaCode: 35);
    expect(ordersCubit.state.items.first.item.unitPrice, 1250.0);

    // Unique draft per project
    final secondDraft = await deliveryRepo.getOrCreateDraftOrder(projectId);
    expect(secondDraft.id, draftId);

    // Remove item
    await ordersCubit.removeItem(ordersCubit.state.items.first.item.id!);
    expect(ordersCubit.state.isEmpty, isTrue);

    await ordersCubit.close();
    await projectsCubit.close();
  });

  test(
      'placeOrder computes total = items + wilaya fee, refuses unavailable wilaya, creates new draft lazily, and cascades on project delete',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Place Order Test',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 200,
      totalBudget: 6000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final ordersCubit = OrdersCubit(
      deliveryRepository: deliveryRepo,
      locationsRepository: locationsRepo,
      projectId: projectId,
    );
    await ordersCubit.loadCart(defaultWilayaCode: 35);

    final products = await storeRepo.getAll();
    final bricks = products.firstWhere((p) => p.name.contains('Bricks'));
    await ordersCubit.addOrUpdateItem(bricks.id!, 100); // 100 * 48 = 4800 DA

    // Unavailable wilaya -> refuses
    await locationsRepo.updateWilayaDelivery(
      code: 35,
      deliveryAvailable: false,
      deliveryFee: 24000,
    );
    await ordersCubit.placeOrder(paymentMethod: 'cash');
    expect(ordersCubit.state.status, OrdersStatus.failure);

    // Available wilaya -> succeeds, total = 4800 + 24000 = 28800
    await locationsRepo.updateWilayaDelivery(
      code: 35,
      deliveryAvailable: true,
      deliveryFee: 24000,
    );
    await ordersCubit.selectWilaya(35);
    ordersCubit.setAddress('Lot B-14');
    await ordersCubit.placeOrder(paymentMethod: 'edahabia');
    expect(ordersCubit.state.status, OrdersStatus.success);
    expect(ordersCubit.state.isOrderConfirmed, isTrue);
    expect(ordersCubit.state.orderHistory.length, 1);
    expect(ordersCubit.state.orderHistory.first.status, 'placed');
    expect(ordersCubit.state.orderHistory.first.total, 28800.0);

    // Lazy new draft after placing
    final nextDraft = await deliveryRepo.getOrCreateDraftOrder(projectId);
    expect(nextDraft.id, isNot(ordersCubit.state.orderHistory.first.id));

    // Deleting project cascades to orders and items
    await projectsCubit.deleteProject(projectId);
    expect(await deliveryRepo.getOrderHistory(projectId), isEmpty);

    await ordersCubit.close();
    await projectsCubit.close();
  });

  test('failure path emits OrdersStatus.failure', () async {
    final ordersCubit = OrdersCubit(
      deliveryRepository: deliveryRepo,
      locationsRepository: locationsRepo,
      projectId: null,
    );
    await ordersCubit.addOrUpdateItem(1, 5);
    expect(ordersCubit.state.status, OrdersStatus.failure);
    expect(ordersCubit.state.errorCode, OrdersErrorCode.noProjectSelected);
    await ordersCubit.close();
  });
}
