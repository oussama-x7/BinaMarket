import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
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

  test('OrdersCubit computes subtotal, direct/pickup delivery fee, and totals',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Cart Test Project',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 200,
      totalBudget: 5000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final ordersCubit = OrdersCubit(
      deliveryRepository: deliveryRepo,
      locationsRepository: locationsRepo,
      projectId: projectId,
    );
    await ordersCubit.loadCart(defaultWilayaCode: 35);
    expect(ordersCubit.state.isEmpty, isTrue);

    final products = await storeRepo.getAll();
    final cement = products.firstWhere((p) => p.name.contains('Cement'));
    await ordersCubit.addOrUpdateItem(cement.id!, 10);

    expect(ordersCubit.state.materialsSubtotal, 12500);
    expect(ordersCubit.state.deliveryCost, 24000);
    expect(ordersCubit.state.orderTotal, 36500);

    ordersCubit.selectDeliveryMethod('pickup');
    expect(ordersCubit.state.deliveryCost, 0);
    expect(ordersCubit.state.orderTotal, 12500);

    await ordersCubit.close();
    await projectsCubit.close();
  });
}
