import 'package:binamarket/core/database/db_constants.dart';

class OrderModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int projectId;
  final String status;
  final int? wilayaCode;
  final int? communeId;
  final String? address;
  final String deliveryMethod;
  final String? paymentMethod;
  final double deliveryFee;
  final double total;
  final String createdAt;

  const OrderModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.projectId,
    this.status = 'draft',
    this.wilayaCode,
    this.communeId,
    this.address,
    this.deliveryMethod = 'direct',
    this.paymentMethod,
    this.deliveryFee = 0.0,
    this.total = 0.0,
    required this.createdAt,
  });

  String get formattedOrderNumber => id == null ? '#BM-NEW' : '#BM-$id';

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map[OrderCols.id] as int?,
      remoteId: map[OrderCols.remoteId] as String?,
      synced: (map[OrderCols.synced] as int? ?? 0) == 1,
      projectId: map[OrderCols.projectId] as int,
      status: map[OrderCols.status] as String? ?? 'draft',
      wilayaCode: map[OrderCols.wilayaCode] as int?,
      communeId: map[OrderCols.communeId] as int?,
      address: map[OrderCols.address] as String?,
      deliveryMethod: map[OrderCols.deliveryMethod] as String? ?? 'direct',
      paymentMethod: map[OrderCols.paymentMethod] as String?,
      deliveryFee: (map[OrderCols.deliveryFee] as num? ?? 0).toDouble(),
      total: (map[OrderCols.total] as num? ?? 0).toDouble(),
      createdAt: map[OrderCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) OrderCols.id: id,
      OrderCols.remoteId: remoteId,
      OrderCols.synced: synced ? 1 : 0,
      OrderCols.projectId: projectId,
      OrderCols.status: status,
      OrderCols.wilayaCode: wilayaCode,
      OrderCols.communeId: communeId,
      OrderCols.address: address,
      OrderCols.deliveryMethod: deliveryMethod,
      OrderCols.paymentMethod: paymentMethod,
      OrderCols.deliveryFee: deliveryFee,
      OrderCols.total: total,
      OrderCols.createdAt: createdAt,
    };
  }

  OrderModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? projectId,
    String? status,
    int? wilayaCode,
    int? communeId,
    String? address,
    String? deliveryMethod,
    String? paymentMethod,
    double? deliveryFee,
    double? total,
    String? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      projectId: projectId ?? this.projectId,
      status: status ?? this.status,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      communeId: communeId ?? this.communeId,
      address: address ?? this.address,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
