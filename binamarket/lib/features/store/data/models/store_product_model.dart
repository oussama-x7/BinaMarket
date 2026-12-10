import 'package:binamarket/core/database/db_constants.dart';

class StoreProductModel {
  final int? id;
  final String? remoteId;
  final String name;
  final String? category;
  final String? unit;
  final double price;
  final int? stock;
  final String? imageUrl;
  final String? specBadge;
  final String? normBadge;
  final String? updatedLabel;
  final String? deliveryLabel;
  final bool hasDelivery;
  final int? supplierId;

  const StoreProductModel({
    this.id,
    this.remoteId,
    required this.name,
    this.category,
    this.unit,
    required this.price,
    this.stock,
    this.imageUrl,
    this.specBadge,
    this.normBadge,
    this.updatedLabel,
    this.deliveryLabel,
    this.hasDelivery = true,
    this.supplierId,
  });

  factory StoreProductModel.fromMap(Map<String, dynamic> map) {
    return StoreProductModel(
      id: map[StoreProductCols.id] as int?,
      remoteId: map[StoreProductCols.remoteId] as String?,
      name: map[StoreProductCols.name] as String,
      category: map[StoreProductCols.category] as String?,
      unit: map[StoreProductCols.unit] as String?,
      price: (map[StoreProductCols.price] as num).toDouble(),
      stock: map[StoreProductCols.stock] as int?,
      imageUrl: map[StoreProductCols.imageUrl] as String?,
      specBadge: map[StoreProductCols.specBadge] as String?,
      normBadge: map[StoreProductCols.normBadge] as String?,
      updatedLabel: map[StoreProductCols.updatedLabel] as String?,
      deliveryLabel: map[StoreProductCols.deliveryLabel] as String?,
      hasDelivery: (map[StoreProductCols.hasDelivery] as int? ?? 1) == 1,
      supplierId: map[StoreProductCols.supplierId] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) StoreProductCols.id: id,
      StoreProductCols.remoteId: remoteId,
      StoreProductCols.name: name,
      StoreProductCols.category: category,
      StoreProductCols.unit: unit,
      StoreProductCols.price: price,
      StoreProductCols.stock: stock,
      StoreProductCols.imageUrl: imageUrl,
      StoreProductCols.specBadge: specBadge,
      StoreProductCols.normBadge: normBadge,
      StoreProductCols.updatedLabel: updatedLabel,
      StoreProductCols.deliveryLabel: deliveryLabel,
      StoreProductCols.hasDelivery: hasDelivery ? 1 : 0,
      StoreProductCols.supplierId: supplierId,
    };
  }

  StoreProductModel copyWith({
    int? id,
    String? remoteId,
    String? name,
    String? category,
    String? unit,
    double? price,
    int? stock,
    String? imageUrl,
    String? specBadge,
    String? normBadge,
    String? updatedLabel,
    String? deliveryLabel,
    bool? hasDelivery,
    int? supplierId,
  }) {
    return StoreProductModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      specBadge: specBadge ?? this.specBadge,
      normBadge: normBadge ?? this.normBadge,
      updatedLabel: updatedLabel ?? this.updatedLabel,
      deliveryLabel: deliveryLabel ?? this.deliveryLabel,
      hasDelivery: hasDelivery ?? this.hasDelivery,
      supplierId: supplierId ?? this.supplierId,
    );
  }
}
