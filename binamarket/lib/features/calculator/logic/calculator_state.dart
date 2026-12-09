import 'package:equatable/equatable.dart';

import 'package:binamarket/features/calculator/data/models/calculator_estimate_model.dart';
import 'package:binamarket/features/calculator/logic/material_calculator.dart';

enum CalculatorStatus { initial, loading, success, failure }

enum CalculatorErrorCode { none, unexpected }

class CalculatorState extends Equatable {
  final CalculatorStatus status;
  final int? projectId;
  final double areaM2;
  final int levelIndex;
  final int lossPercent;
  final CalculationResult result;
  final List<CalculatorEstimateModel> savedEstimates;
  final bool isSaved;
  final int? lastSavedEstimateId;
  final CalculatorErrorCode errorCode;
  final String? debugError;

  CalculatorState({
    this.status = CalculatorStatus.initial,
    this.projectId,
    this.areaM2 = 180.0,
    this.levelIndex = 1,
    this.lossPercent = 10,
    CalculationResult? result,
    this.savedEstimates = const [],
    this.isSaved = false,
    this.lastSavedEstimateId,
    this.errorCode = CalculatorErrorCode.none,
    this.debugError,
  }) : result = result ??
            MaterialCalculator.calculate(
              areaM2: areaM2,
              levelIndex: levelIndex,
              lossPercent: lossPercent,
            );

  String get levelLabel => MaterialCalculator.levelLabels[levelIndex];
  bool get canDecrementLevel => levelIndex > 0;
  bool get canIncrementLevel =>
      levelIndex < MaterialCalculator.levelLabels.length - 1;
  bool get canDecrementLoss => lossPercent > 4;
  bool get canIncrementLoss => lossPercent < 20;

  CalculatorState copyWith({
    CalculatorStatus? status,
    int? projectId,
    bool clearProjectId = false,
    double? areaM2,
    int? levelIndex,
    int? lossPercent,
    CalculationResult? result,
    List<CalculatorEstimateModel>? savedEstimates,
    bool? isSaved,
    int? lastSavedEstimateId,
    bool clearLastSavedEstimateId = false,
    CalculatorErrorCode? errorCode,
    String? debugError,
    bool clearError = false,
  }) {
    return CalculatorState(
      status: status ?? this.status,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      areaM2: areaM2 ?? this.areaM2,
      levelIndex: levelIndex ?? this.levelIndex,
      lossPercent: lossPercent ?? this.lossPercent,
      result: result ?? this.result,
      savedEstimates: savedEstimates ?? this.savedEstimates,
      isSaved: isSaved ?? this.isSaved,
      lastSavedEstimateId: clearLastSavedEstimateId
          ? null
          : (lastSavedEstimateId ?? this.lastSavedEstimateId),
      errorCode: clearError ? CalculatorErrorCode.none : (errorCode ?? this.errorCode),
      debugError: clearError ? null : (debugError ?? this.debugError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        projectId,
        areaM2,
        levelIndex,
        lossPercent,
        result,
        savedEstimates
            .map((e) => '${e.id}:${e.areaM2}:${e.levelIndex}:${e.lossPercent}')
            .toList(),
        isSaved,
        lastSavedEstimateId,
        errorCode,
        debugError,
      ];
}
