import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/calculator/logic/calculator_cubit.dart';
import 'package:binamarket/features/calculator/logic/calculator_state.dart';
import 'package:binamarket/features/calculator/logic/material_calculator.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late CalculatorRepository calculatorRepo;
  late ProjectsRepository projectsRepo;
  late ProfileRepository profileRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DbHelper.instance.openInMemoryForTest();
    calculatorRepo = CalculatorRepository();
    projectsRepo = ProjectsRepository();
    profileRepo = ProfileRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('pure MaterialCalculator returns exact baseline and scaled quantities',
      () {
    final baseline = MaterialCalculator.calculate(
      areaM2: 180,
      levelIndex: 1,
      lossPercent: 10,
    );
    expect(baseline.materials.length, 5);
    expect(baseline.materials[0].primaryQuantity, 420); // Cement bags
    expect(baseline.materials[0].tagText, '~21 t');
    expect(baseline.materials[1].primaryQuantity, 45); // Sand m3
    expect(baseline.materials[1].tagText, '~3 trucks 15m³');
    expect(baseline.materials[2].primaryQuantity, 38); // Gravel m3
    expect(baseline.materials[3].primaryQuantity, 3800); // Bricks pcs
    expect(baseline.materials[4].primaryQuantity, 4.8); // Rebar tonnes
    expect(baseline.totalRangeText, '1,410,000 – 1,575,000');

    final scaled = MaterialCalculator.calculate(
      areaM2: 240,
      levelIndex: 2,
      lossPercent: 12,
    );
    expect(scaled.materials[0].primaryQuantity, 855);
    expect(scaled.totalMinDa, greaterThan(baseline.totalMinDa));
  });

  test(
      'saving an estimate stores estimate + 5 items and reloading restores exact values',
      () async {
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Building Test',
      buildingTypeLabel: 'Building',
      wilayaCode: 16,
      areaM2: 240,
      totalBudget: 6000000,
    );
    final project = projectsCubit.state.selectedProject!;
    final projectId = project.id!;

    final calcCubit = CalculatorCubit(
      calculatorRepository: calculatorRepo,
      projectId: projectId,
    );
    await calcCubit.loadEstimates(projectId);
    expect(calcCubit.state.isSaved, isFalse);

    calcCubit.calculate(areaM2: 240, levelIndex: 2, lossPercent: 12);
    final liveResult = calcCubit.state.result;

    await calcCubit.saveEstimate(
      projectId: projectId,
      buildingType: project.buildingType,
    );
    expect(calcCubit.state.status, CalculatorStatus.success);
    expect(calcCubit.state.isSaved, isTrue);
    expect(calcCubit.state.savedEstimates.length, 1);

    final estimateId = calcCubit.state.savedEstimates.first.id!;
    final dbItems = await calculatorRepo.getItemsByEstimate(estimateId);
    expect(dbItems.length, 5);
    expect(dbItems.every((i) => i.productId == null), isTrue);

    // Calling saveEstimate again with unchanged inputs does not insert duplicate
    await calcCubit.saveEstimate(
      projectId: projectId,
      buildingType: project.buildingType,
    );
    expect((await calculatorRepo.getEstimatesByProject(projectId)).length, 1);

    // Changing any input resets isSaved to false
    calcCubit.incrementLoss();
    expect(calcCubit.state.isSaved, isFalse);

    // Reloading in a fresh cubit restores inputs, isSaved=true, and exact derived result
    final calcCubit2 = CalculatorCubit(
      calculatorRepository: calculatorRepo,
      projectId: projectId,
    );
    await calcCubit2.loadEstimates(projectId);
    expect(calcCubit2.state.isSaved, isTrue);
    expect(calcCubit2.state.areaM2, 240);
    expect(calcCubit2.state.levelIndex, 2);
    expect(calcCubit2.state.lossPercent, 12);
    expect(calcCubit2.state.result, liveResult);

    // Deleting estimate removes its items
    await calcCubit2.deleteEstimate(estimateId);
    expect(calcCubit2.state.savedEstimates, isEmpty);
    expect(await calculatorRepo.getItemsByEstimate(estimateId), isEmpty);

    // Save again and delete project -> cascades to estimates and items
    await calcCubit2.saveEstimate(
      projectId: projectId,
      buildingType: project.buildingType,
    );
    final est2Id = calcCubit2.state.savedEstimates.first.id!;
    await projectsCubit.deleteProject(projectId);
    expect(await calculatorRepo.getEstimatesByProject(projectId), isEmpty);
    expect(await calculatorRepo.getItemsByEstimate(est2Id), isEmpty);

    await calcCubit.close();
    await calcCubit2.close();
    await projectsCubit.close();
  });

  test('failure paths emit CalculatorStatus.failure', () async {
    final calcCubit = CalculatorCubit(
      calculatorRepository: calculatorRepo,
      projectId: 99999,
    );

    await calcCubit.deleteEstimate(99999);
    expect(calcCubit.state.status, CalculatorStatus.failure);
    expect(calcCubit.state.errorCode, CalculatorErrorCode.unexpected);

    await calcCubit.saveEstimate(projectId: 99999);
    expect(calcCubit.state.status, CalculatorStatus.failure);
    expect(calcCubit.state.errorCode, CalculatorErrorCode.unexpected);

    await calcCubit.close();
  });

  test('saving estimate matches product_id via materialToProductName when catalogue is seeded',
      () async {
    final storeRepo = StoreRepository();
    await storeRepo.seedCatalogueIfEmpty();

    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    await projectsCubit.init();
    await projectsCubit.createProject(
      name: 'Match Test',
      buildingTypeLabel: 'House',
      wilayaCode: 16,
      areaM2: 180,
      totalBudget: 5000000,
    );
    final projectId = projectsCubit.state.selectedProjectId!;

    final calcCubit = CalculatorCubit(
      calculatorRepository: calculatorRepo,
      projectId: projectId,
    );
    await calcCubit.saveEstimate(projectId: projectId, buildingType: 'house');
    final estimateId = calcCubit.state.savedEstimates.first.id!;
    final items = await calculatorRepo.getItemsByEstimate(estimateId);

    final gravel = items.firstWhere((i) => i.materialName.contains('Gravel'));
    expect(gravel.productId, isNull);
    final cement = items.firstWhere((i) => i.materialName.contains('Cement'));
    expect(cement.productId, isNotNull);

    await calcCubit.close();
    await projectsCubit.close();
  });
}
