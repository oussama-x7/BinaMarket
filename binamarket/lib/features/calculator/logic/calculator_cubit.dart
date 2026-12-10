import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/calculator/data/models/calculator_estimate_model.dart';
import 'package:binamarket/features/calculator/data/models/calculator_material_item_model.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/calculator/logic/calculator_state.dart';
import 'package:binamarket/features/calculator/logic/material_calculator.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  final CalculatorRepository _calculatorRepository;

  CalculatorCubit({required this._calculatorRepository, int? projectId})
    : super(CalculatorState(projectId: projectId));

  Future<void> loadEstimates(int? projectId) async {
    if (projectId == null) {
      emit(
        state.copyWith(
          status: CalculatorStatus.success,
          clearProjectId: true,
          savedEstimates: const [],
          isSaved: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: CalculatorStatus.loading,
        projectId: projectId,
        clearError: true,
      ),
    );
    try {
      final estimates = await _calculatorRepository.getEstimatesByProject(
        projectId,
      );
      if (isClosed) return;

      if (estimates.isNotEmpty) {
        final latest = estimates.first;
        final area = latest.areaM2 ?? 180.0;
        final level = latest.levelIndex;
        final loss = latest.lossPercent;
        final computed = MaterialCalculator.calculate(
          areaM2: area,
          levelIndex: level,
          lossPercent: loss,
        );
        emit(
          state.copyWith(
            status: CalculatorStatus.success,
            projectId: projectId,
            areaM2: area,
            levelIndex: level,
            lossPercent: loss,
            result: computed,
            savedEstimates: estimates,
            isSaved: true,
          ),
        );
      } else {
        final computed = MaterialCalculator.calculate(
          areaM2: 180.0,
          levelIndex: 1,
          lossPercent: 10,
        );
        emit(
          state.copyWith(
            status: CalculatorStatus.success,
            projectId: projectId,
            areaM2: 180.0,
            levelIndex: 1,
            lossPercent: 10,
            result: computed,
            savedEstimates: const [],
            isSaved: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('CalculatorCubit.loadEstimates failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CalculatorStatus.failure,
          errorCode: CalculatorErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  void setArea(double areaM2) {
    final safeArea = areaM2 > 0 ? areaM2 : 180.0;
    if (safeArea == state.areaM2 && !state.isSaved) return;
    final isDifferentFromSaved = _differsFromLatestSaved(
      areaM2: safeArea,
      levelIndex: state.levelIndex,
      lossPercent: state.lossPercent,
    );
    emit(
      state.copyWith(
        areaM2: safeArea,
        isSaved: !isDifferentFromSaved && state.savedEstimates.isNotEmpty,
      ),
    );
  }

  void incrementLevel() {
    if (!state.canIncrementLevel) return;
    final nextLevel = state.levelIndex + 1;
    emit(state.copyWith(levelIndex: nextLevel, isSaved: false));
  }

  void decrementLevel() {
    if (!state.canDecrementLevel) return;
    final nextLevel = state.levelIndex - 1;
    emit(state.copyWith(levelIndex: nextLevel, isSaved: false));
  }

  void incrementLoss() {
    if (!state.canIncrementLoss) return;
    final nextLoss = state.lossPercent + 2;
    emit(state.copyWith(lossPercent: nextLoss, isSaved: false));
  }

  void decrementLoss() {
    if (!state.canDecrementLoss) return;
    final nextLoss = state.lossPercent - 2;
    emit(state.copyWith(lossPercent: nextLoss, isSaved: false));
  }

  void calculate({double? areaM2, int? levelIndex, int? lossPercent}) {
    final targetArea = areaM2 ?? state.areaM2;
    final targetLevel = levelIndex ?? state.levelIndex;
    final targetLoss = lossPercent ?? state.lossPercent;

    final result = MaterialCalculator.calculate(
      areaM2: targetArea,
      levelIndex: targetLevel,
      lossPercent: targetLoss,
    );

    final differs = _differsFromLatestSaved(
      areaM2: result.areaM2,
      levelIndex: result.levelIndex,
      lossPercent: result.lossPercent,
    );

    emit(
      state.copyWith(
        areaM2: result.areaM2,
        levelIndex: result.levelIndex,
        lossPercent: result.lossPercent,
        result: result,
        isSaved: !differs && state.savedEstimates.isNotEmpty,
        clearError: true,
      ),
    );
  }

  Future<void> saveEstimate({
    required int projectId,
    String? buildingType,
    String? title,
  }) async {
    // Only insert if inputs differ from the last saved estimate
    if (!_differsFromLatestSaved(
      areaM2: state.areaM2,
      levelIndex: state.levelIndex,
      lossPercent: state.lossPercent,
    )) {
      return;
    }

    emit(
      state.copyWith(
        status: CalculatorStatus.loading,
        clearError: true,
        clearLastSavedEstimateId: true,
      ),
    );
    try {
      final dbBuildingType = BuildingType.fromDb(buildingType).dbValue;
      final estimate = CalculatorEstimateModel(
        projectId: projectId,
        title: title ?? 'Estimate (${state.areaM2.round()} m²)',
        buildingType: dbBuildingType,
        areaM2: state.areaM2,
        levelIndex: state.levelIndex,
        lossPercent: state.lossPercent,
        createdAt: DateTime.now().toIso8601String(),
      );

      final items = state.result.materials
          .map(
            (m) => CalculatorMaterialItemModel(
              estimateId: 0,
              materialName: m.materialName,
              quantity: m.primaryQuantity,
              unit: m.unit,
              // TODO: match productId by materialName once store_products is seeded
              productId: null,
            ),
          )
          .toList();

      final savedId = await _calculatorRepository.saveEstimateWithItems(
        estimate,
        items,
      );
      if (savedId <= 0) {
        throw StateError('Insert estimate returned invalid id $savedId');
      }

      final estimates = await _calculatorRepository.getEstimatesByProject(
        projectId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CalculatorStatus.success,
          projectId: projectId,
          savedEstimates: estimates,
          isSaved: true,
          lastSavedEstimateId: savedId,
        ),
      );
    } catch (e) {
      debugPrint('CalculatorCubit.saveEstimate failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CalculatorStatus.failure,
          errorCode: CalculatorErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  void clearLastSavedEstimateId() {
    if (state.lastSavedEstimateId == null) return;
    emit(state.copyWith(clearLastSavedEstimateId: true));
  }

  Future<void> deleteEstimate(int id) async {
    emit(state.copyWith(status: CalculatorStatus.loading, clearError: true));
    try {
      final deleted = await _calculatorRepository.delete(id);
      if (deleted == 0) {
        throw StateError('Estimate $id not found');
      }
      final projectId = state.projectId;
      final estimates = projectId != null
          ? await _calculatorRepository.getEstimatesByProject(projectId)
          : const <CalculatorEstimateModel>[];
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CalculatorStatus.success,
          savedEstimates: estimates,
          isSaved: false,
        ),
      );
    } catch (e) {
      debugPrint('CalculatorCubit.deleteEstimate failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CalculatorStatus.failure,
          errorCode: CalculatorErrorCode.unexpected,
          debugError: e.toString(),
        ),
      );
    }
  }

  bool _differsFromLatestSaved({
    required double areaM2,
    required int levelIndex,
    required int lossPercent,
  }) {
    if (state.savedEstimates.isEmpty) return true;
    final latest = state.savedEstimates.first;
    return latest.areaM2 != areaM2 ||
        latest.levelIndex != levelIndex ||
        latest.lossPercent != lossPercent;
  }
}
