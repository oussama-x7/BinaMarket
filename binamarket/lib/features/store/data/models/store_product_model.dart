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
      supplierId: supplierId ?? this.supplierId,
    );
  }
}
