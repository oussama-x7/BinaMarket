import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/premium/data/repositories/premium_repository.dart';
import 'package:binamarket/features/premium/logic/premium_cubit.dart';
import 'package:binamarket/features/premium/logic/premium_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late PremiumRepository premiumRepo;
  late ProfileRepository profileRepo;
  late ProjectsRepository projectsRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DbHelper.instance.openInMemoryForTest();
    premiumRepo = PremiumRepository();
    profileRepo = ProfileRepository();
    projectsRepo = ProjectsRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test(
      'seeds 3 professionals once, creates requests with null and non-null project, and cascades on user delete',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Villa Premium',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 200,
      totalBudget: 5000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final cubit = PremiumCubit(
      premiumRepository: premiumRepo,
      profileRepository: profileRepo,
    );
    await cubit.loadPremium();
    expect(cubit.state.status, PremiumStatus.success);
    expect(cubit.state.professionals.length, 3);

    final profId = cubit.state.professionals.first.id;
    await cubit.submitRequest(
      professionalId: profId,
      projectId: projectId,
      serviceName: 'Architectural Plans',
      message: 'Need permit plans',
    );
    expect(cubit.state.requests.length, 1);
    expect(cubit.state.requests.first.serviceType, 'plan');
    expect(cubit.state.requests.first.projectId, projectId);

    // Null project ('Other unlisted site')
    await cubit.submitRequest(
      professionalId: profId,
      projectId: null,
      serviceName: '3D Design',
      message: 'Need 3D render',
    );
    expect(cubit.state.requests.length, 2);
    expect(cubit.state.requests.first.serviceType, 'design_3d');
    expect(cubit.state.requests.first.projectId, isNull);

    // Deleting user cascades to premium_requests
    final uid = cubit.state.userId!;
    await profileRepo.delete(uid);
    expect(await premiumRepo.getRequestsByUser(uid), isEmpty);

    await cubit.close();
    await projectsCubit.close();
  });

  test('failure path emits PremiumStatus.failure', () async {
    final cubit = PremiumCubit(
      premiumRepository: _FailingPremiumRepository(),
      profileRepository: profileRepo,
    );
    await cubit.loadPremium(userId: 1);
    expect(cubit.state.status, PremiumStatus.failure);
    expect(cubit.state.errorCode, PremiumErrorCode.loadFailed);
    await cubit.close();
  });
}

class _FailingPremiumRepository extends PremiumRepository {
  @override
  Future<void> seedProfessionalsIfEmpty() {
    throw StateError('Simulated DB error');
  }
}
