import 'package:equatable/equatable.dart';

import 'package:binamarket/core/locations/commune_model.dart';
import 'package:binamarket/features/delivery/data/models/order_model.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';

enum OrdersStatus { initial, loading, success, failure }

enum OrdersErrorCode {
  none,
  invalidQuantity,
  noProjectSelected,
  emptyOrder,
  deliveryUnavailable,
  unexpected,
}

class OrdersState extends Equatable {
  final OrdersStatus status;
  final int? projectId;
  final OrderModel? draftOrder;
  final List<CartLineItem> items;
  final List<OrderModel> orderHistory;
  final String deliveryMethod; // 'direct' | 'pickup'
  final int? selectedWilayaCode;
  final List<CommuneModel> communes;
  final int? selectedCommuneId;
  final String address;
  final bool wilayaDeliveryAvailable;
  final double wilayaDeliveryFee;
  final int? lastPlacedOrderId;
  final OrdersErrorCode errorCode;
  final String? debugError;

  const OrdersState({
    this.status = OrdersStatus.initial,
    this.projectId,
    this.draftOrder,
    this.items = const [],
    this.orderHistory = const [],
    this.deliveryMethod = 'direct',
    this.selectedWilayaCode,
    this.communes = const [],
    this.selectedCommuneId,
    this.address = '',
    this.wilayaDeliveryAvailable = true,
    this.wilayaDeliveryFee = 24000.0,
    this.lastPlacedOrderId,
    this.errorCode = OrdersErrorCode.none,
    this.debugError,
  });

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.length;
  bool get isOrderConfirmed => lastPlacedOrderId != null;

  double get materialsSubtotal =>
      items.fold(0.0, (sum, line) => sum + line.lineTotal);

  double get deliveryCost =>
      deliveryMethod == 'direct' ? wilayaDeliveryFee : 0.0;

  double get orderTotal => materialsSubtotal + deliveryCost;

  String get lastOrderNumber =>
      lastPlacedOrderId == null ? '#BM-NEW' : '#BM-$lastPlacedOrderId';

  OrdersState copyWith({
    OrdersStatus? status,
    int? projectId,
    bool clearProjectId = false,
    OrderModel? draftOrder,
    bool clearDraftOrder = false,
    List<CartLineItem>? items,
    List<OrderModel>? orderHistory,
    String? deliveryMethod,
    int? selectedWilayaCode,
    List<CommuneModel>? communes,
    int? selectedCommuneId,
    bool clearSelectedCommuneId = false,
    String? address,
    bool? wilayaDeliveryAvailable,
    double? wilayaDeliveryFee,
    int? lastPlacedOrderId,
    bool clearLastPlacedOrderId = false,
    OrdersErrorCode? errorCode,
    String? debugError,
    bool clearError = false,
  }) {
    return OrdersState(
      status: status ?? this.status,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      draftOrder: clearDraftOrder ? null : (draftOrder ?? this.draftOrder),
      items: items ?? this.items,
      orderHistory: orderHistory ?? this.orderHistory,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      selectedWilayaCode: selectedWilayaCode ?? this.selectedWilayaCode,
      communes: communes ?? this.communes,
      selectedCommuneId: clearSelectedCommuneId
          ? null
          : (selectedCommuneId ?? this.selectedCommuneId),
      address: address ?? this.address,
      wilayaDeliveryAvailable:
          wilayaDeliveryAvailable ?? this.wilayaDeliveryAvailable,
      wilayaDeliveryFee: wilayaDeliveryFee ?? this.wilayaDeliveryFee,
      lastPlacedOrderId: clearLastPlacedOrderId
          ? null
          : (lastPlacedOrderId ?? this.lastPlacedOrderId),
      errorCode: clearError ? OrdersErrorCode.none : (errorCode ?? this.errorCode),
      debugError: clearError ? null : (debugError ?? this.debugError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        projectId,
        draftOrder?.id,
        items.map((i) => '${i.item.id}:${i.item.quantity}:${i.item.unitPrice}').toList(),
        orderHistory.map((o) => '${o.id}:${o.status}:${o.total}').toList(),
        deliveryMethod,
        selectedWilayaCode,
        communes.length,
        selectedCommuneId,
        address,
        wilayaDeliveryAvailable,
        wilayaDeliveryFee,
        lastPlacedOrderId,
        errorCode,
        debugError,
      ];
}
