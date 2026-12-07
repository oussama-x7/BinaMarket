import 'package:binamarket/core/database/db_constants.dart';

class CalculatorMaterialItemModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int estimateId;
  final String materialName;
  final double? quantity;
  final String? unit;
  final int? productId;

  const CalculatorMaterialItemModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.estimateId,
    required this.materialName,
    this.quantity,
    this.unit,
    this.productId,
  });

  factory CalculatorMaterialItemModel.fromMap(Map<String, dynamic> map) {
    return CalculatorMaterialItemModel(
      id: map[CalculatorMaterialItemCols.id] as int?,
      remoteId: map[CalculatorMaterialItemCols.remoteId] as String?,
      synced: (map[CalculatorMaterialItemCols.synced] as int? ?? 0) == 1,
      estimateId: map[CalculatorMaterialItemCols.estimateId] as int,
      materialName: map[CalculatorMaterialItemCols.materialName] as String,
      quantity: (map[CalculatorMaterialItemCols.quantity] as num?)?.toDouble(),
      unit: map[CalculatorMaterialItemCols.unit] as String?,
      productId: map[CalculatorMaterialItemCols.productId] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) CalculatorMaterialItemCols.id: id,
      CalculatorMaterialItemCols.remoteId: remoteId,
      CalculatorMaterialItemCols.synced: synced ? 1 : 0,
      CalculatorMaterialItemCols.estimateId: estimateId,
      CalculatorMaterialItemCols.materialName: materialName,
      CalculatorMaterialItemCols.quantity: quantity,
      CalculatorMaterialItemCols.unit: unit,
      CalculatorMaterialItemCols.productId: productId,
    };
  }

  CalculatorMaterialItemModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? estimateId,
    String? materialName,
    double? quantity,
    String? unit,
    int? productId,
  }) {
    return CalculatorMaterialItemModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      estimateId: estimateId ?? this.estimateId,
      materialName: materialName ?? this.materialName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      productId: productId ?? this.productId,
    );
  }
}
