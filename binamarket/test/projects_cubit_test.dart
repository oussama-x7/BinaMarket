import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/project_tracking_cubit.dart';
import 'package:binamarket/features/projects/logic/project_tracking_state.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/projects/logic/projects_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late ProjectsRepository projectsRepo;
  late ProfileRepository profileRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DbHelper.instance.openInMemoryForTest();
    projectsRepo = ProjectsRepository();
    profileRepo = ProfileRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('init is idempotent for default user and restores selectedProjectId',
      () async {
    final cubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await cubit.init();
    expect(cubit.state.status, ProjectsStatus.success);
    expect(cubit.state.projects, isEmpty);
    expect(cubit.state.selectedProjectId, isNull);

    await cubit.init();
    final users = await profileRepo.getAll();
    expect(users.length, 1);

    await cubit.createProject(
      name: 'Building Alpha',
      buildingTypeLabel: 'Building',
      wilayaCode: 16,
      areaM2: 320,
      totalBudget: 1000001,
    );
    final createdId = cubit.state.selectedProjectId!;
    expect(cubit.state.projects.length, 1);
    expect(cubit.state.selectedProject?.buildingType, 'other');
    expect(cubit.state.selectedProject?.buildingTypeEnum.label, 'Building');

    // New cubit instance restores selectedProjectId from SharedPreferences
    final cubit2 = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await cubit2.init();
    expect(cubit2.state.selectedProjectId, createdId);

    await cubit.close();
    await cubit2.close();
  });

  test(
      'creating a project splits budget across 6 phases summing exactly to totalBudget',
      () async {
    final cubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await cubit.init();

    await cubit.createProject(
      name: 'Villa Odd Budget',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 240,
      totalBudget: 1000001,
    );

    final projectId = cubit.state.selectedProjectId!;
    final phases = await projectsRepo.getPhasesByProject(projectId);
    expect(phases.length, 6);
    expect(phases.first.status, 'in_progress');
    expect(phases.skip(1).every((p) => p.status == 'not_started'), isTrue);

    final sum = phases.fold<double>(
      0.0,
      (acc, p) => acc + (p.allocatedBudget ?? 0.0),
    );
    expect(sum, 1000001.0);

    await cubit.close();
  });

  test(
      'ProjectTrackingCubit tracks expenses, remaining budget, and completes active phase',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Villa Tracking',
      buildingTypeLabel: 'House',
      wilayaCode: 35,
      areaM2: 200,
      totalBudget: 5000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final trackingCubit = ProjectTrackingCubit(
      projectsRepository: projectsRepo,
      projectId: projectId,
    );
    await trackingCubit.loadTracking();
    expect(trackingCubit.state.status, ProjectTrackingStatus.success);
    expect(trackingCubit.state.remainingBudget, 5000000);
    expect(trackingCubit.state.activePhase?.name, 'Studies & Permits');

    // Add expense -> decreases remaining budget and links to active phase
    await trackingCubit.addExpense(amount: 150000, description: 'Soil Study');
    expect(trackingCubit.state.remainingBudget, 4850000);
    expect(trackingCubit.state.expenses.length, 1);
    expect(
      trackingCubit.state.spentForPhase(trackingCubit.state.activePhase?.id),
      150000,
    );

    // Complete active phase -> marks Studies & Permits done (100%) and starts Foundations
    await trackingCubit.completeActivePhase();
    expect(trackingCubit.state.phases[0].status, 'done');
    expect(trackingCubit.state.phases[0].progressPercent, 100);
    expect(trackingCubit.state.phases[1].status, 'in_progress');

    // Delete expense -> restores remaining budget
    final expId = trackingCubit.state.expenses.first.id!;
    await trackingCubit.deleteExpense(expId);
    expect(trackingCubit.state.remainingBudget, 5000000);
    expect(trackingCubit.state.expenses, isEmpty);

    // Delete project -> cascades to phases & expenses
    await projectsCubit.deleteProject(projectId);
    expect(projectsCubit.state.projects, isEmpty);
    expect(projectsCubit.state.selectedProjectId, isNull);
    expect(await projectsRepo.getPhasesByProject(projectId), isEmpty);
    expect(await projectsRepo.getExpensesByProject(projectId), isEmpty);

    await trackingCubit.close();
    await projectsCubit.close();
  });

  test('failure paths emit failure state', () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();

    await projectsCubit.deleteProject(99999);
    expect(projectsCubit.state.status, ProjectsStatus.failure);
    expect(projectsCubit.state.errorMessage, isNotNull);

    final trackingCubit = ProjectTrackingCubit(
      projectsRepository: projectsRepo,
      projectId: 99999,
    );
    await trackingCubit.loadTracking();
    expect(trackingCubit.state.status, ProjectTrackingStatus.failure);
    expect(trackingCubit.state.errorMessage, isNotNull);

    await trackingCubit.close();
    await projectsCubit.close();
  });
}
