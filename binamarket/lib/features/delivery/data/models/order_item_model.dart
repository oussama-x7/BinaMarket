import 'package:binamarket/core/database/db_constants.dart';

class OrderItemModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int orderId;
  final int productId;
  final int quantity;
  final double unitPrice;

  const OrderItemModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map[OrderItemCols.id] as int?,
      remoteId: map[OrderItemCols.remoteId] as String?,
      synced: (map[OrderItemCols.synced] as int? ?? 0) == 1,
      orderId: map[OrderItemCols.orderId] as int,
      productId: map[OrderItemCols.productId] as int,
      quantity: map[OrderItemCols.quantity] as int,
      unitPrice: (map[OrderItemCols.unitPrice] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) OrderItemCols.id: id,
      OrderItemCols.remoteId: remoteId,
      OrderItemCols.synced: synced ? 1 : 0,
      OrderItemCols.orderId: orderId,
      OrderItemCols.productId: productId,
      OrderItemCols.quantity: quantity,
      OrderItemCols.unitPrice: unitPrice,
    };
  }

  OrderItemModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? orderId,
    int? productId,
    int? quantity,
    double? unitPrice,
  }) {
    return OrderItemModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}
