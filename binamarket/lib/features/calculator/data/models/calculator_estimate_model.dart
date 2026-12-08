import 'package:binamarket/core/database/db_constants.dart';

class CalculatorEstimateModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int projectId;
  final String? title;
  final String? buildingType;
  final double? areaM2;
  final int levelIndex;
  final int lossPercent;
  final String createdAt;

  const CalculatorEstimateModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.projectId,
    this.title,
    this.buildingType,
    this.areaM2,
    this.levelIndex = 1,
    this.lossPercent = 10,
    required this.createdAt,
  });

  factory CalculatorEstimateModel.fromMap(Map<String, dynamic> map) {
    return CalculatorEstimateModel(
      id: map[CalculatorEstimateCols.id] as int?,
      remoteId: map[CalculatorEstimateCols.remoteId] as String?,
      synced: (map[CalculatorEstimateCols.synced] as int? ?? 0) == 1,
      projectId: map[CalculatorEstimateCols.projectId] as int,
      title: map[CalculatorEstimateCols.title] as String?,
      buildingType: map[CalculatorEstimateCols.buildingType] as String?,
      areaM2: (map[CalculatorEstimateCols.areaM2] as num?)?.toDouble(),
      levelIndex: map[CalculatorEstimateCols.levelIndex] as int? ?? 1,
      lossPercent: map[CalculatorEstimateCols.lossPercent] as int? ?? 10,
      createdAt: map[CalculatorEstimateCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) CalculatorEstimateCols.id: id,
      CalculatorEstimateCols.remoteId: remoteId,
      CalculatorEstimateCols.synced: synced ? 1 : 0,
      CalculatorEstimateCols.projectId: projectId,
      CalculatorEstimateCols.title: title,
      CalculatorEstimateCols.buildingType: buildingType,
      CalculatorEstimateCols.areaM2: areaM2,
      CalculatorEstimateCols.levelIndex: levelIndex,
      CalculatorEstimateCols.lossPercent: lossPercent,
      CalculatorEstimateCols.createdAt: createdAt,
    };
  }

  CalculatorEstimateModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? projectId,
    String? title,
    String? buildingType,
    double? areaM2,
    int? levelIndex,
    int? lossPercent,
    String? createdAt,
  }) {
    return CalculatorEstimateModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      buildingType: buildingType ?? this.buildingType,
      areaM2: areaM2 ?? this.areaM2,
      levelIndex: levelIndex ?? this.levelIndex,
      lossPercent: lossPercent ?? this.lossPercent,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
