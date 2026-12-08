import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final DeliveryRepository _deliveryRepository;
  final LocationsRepository _locationsRepository;
  final int? projectId;

  OrdersCubit({
    required DeliveryRepository deliveryRepository,
    required LocationsRepository locationsRepository,
    required this.projectId,
  })  : _deliveryRepository = deliveryRepository,
        _locationsRepository = locationsRepository,
        super(OrdersState(projectId: projectId));

  Future<void> loadCart({int? defaultWilayaCode}) async {
    final pid = projectId;
    if (pid == null) {
      emit(state.copyWith(
        status: OrdersStatus.success,
        clearProjectId: true,
        clearDraftOrder: true,
        items: const [],
        orderHistory: const [],
      ));
      return;
    }

    emit(state.copyWith(
      status: OrdersStatus.loading,
      projectId: pid,
      clearError: true,
    ));
    try {
      final draft = await _deliveryRepository.getOrCreateDraftOrder(pid);
      final items = await _deliveryRepository.getCartLinesByOrder(draft.id!);
      final history = await _deliveryRepository.getOrderHistory(pid);

      final wilayaCode =
          draft.wilayaCode ?? state.selectedWilayaCode ?? defaultWilayaCode ?? 35;
      final wilaya = await _locationsRepository.getWilayaByCode(wilayaCode);
      final communes =
          await _locationsRepository.getCommunesByWilaya(wilayaCode);
      final communeId = draft.communeId ??
          state.selectedCommuneId ??
          (communes.isNotEmpty ? communes.first.id : null);

      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.success,
        projectId: pid,
        draftOrder: draft,
        items: items,
        orderHistory: history,
        selectedWilayaCode: wilayaCode,
        communes: communes,
        selectedCommuneId: communeId,
        clearSelectedCommuneId: communeId == null,
        wilayaDeliveryAvailable: wilaya?.deliveryAvailable ?? false,
        wilayaDeliveryFee: wilaya?.deliveryFee ?? 24000.0,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Failed to load cart: $e',
      ));
    }
  }

  Future<void> addOrUpdateItem(int productId, int quantity) async {
    if (quantity <= 0) {
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Quantity must be greater than 0',
      ));
      return;
    }
    final pid = projectId;
    if (pid == null) {
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Please create or select a project first.',
      ));
      return;
    }

    emit(state.copyWith(status: OrdersStatus.loading, clearError: true));
    try {
      final draft = await _deliveryRepository.getOrCreateDraftOrder(pid);
      await _deliveryRepository.addOrUpdateItem(draft.id!, productId, quantity);
      final items = await _deliveryRepository.getCartLinesByOrder(draft.id!);
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.success,
        draftOrder: draft,
        items: items,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Failed to update cart item: $e',
      ));
    }
  }

  Future<void> incrementItem(CartLineItem line) async {
    await addOrUpdateItem(line.item.productId, line.item.quantity + 1);
  }

  Future<void> decrementItem(CartLineItem line) async {
    if (line.item.quantity <= 1) {
      if (line.item.id != null) {
        await removeItem(line.item.id!);
      }
      return;
    }
    await addOrUpdateItem(line.item.productId, line.item.quantity - 1);
  }

  Future<void> removeItem(int itemId) async {
    final pid = projectId;
    if (pid == null) return;
    emit(state.copyWith(status: OrdersStatus.loading, clearError: true));
    try {
      final deleted = await _deliveryRepository.removeItem(itemId);
      if (deleted == 0) {
        throw StateError('Cart item $itemId not found');
      }
      final draft = state.draftOrder ??
          await _deliveryRepository.getOrCreateDraftOrder(pid);
      final items = await _deliveryRepository.getCartLinesByOrder(draft.id!);
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.success,
        draftOrder: draft,
        items: items,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Failed to remove item: $e',
      ));
    }
  }

  void selectDeliveryMethod(String method) {
    if (state.deliveryMethod == method) return;
    emit(state.copyWith(deliveryMethod: method, clearError: true));
  }

  Future<void> selectWilaya(int wilayaCode) async {
    emit(state.copyWith(status: OrdersStatus.loading, clearError: true));
    try {
      final wilaya = await _locationsRepository.getWilayaByCode(wilayaCode);
      final communes =
          await _locationsRepository.getCommunesByWilaya(wilayaCode);
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.success,
        selectedWilayaCode: wilayaCode,
        communes: communes,
        selectedCommuneId: communes.isNotEmpty ? communes.first.id : null,
        clearSelectedCommuneId: communes.isEmpty,
        wilayaDeliveryAvailable: wilaya?.deliveryAvailable ?? false,
        wilayaDeliveryFee: wilaya?.deliveryFee ?? 24000.0,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Failed to load wilaya: $e',
      ));
    }
  }

  void selectCommune(int? communeId) {
    emit(state.copyWith(
      selectedCommuneId: communeId,
      clearSelectedCommuneId: communeId == null,
    ));
  }

  void setAddress(String address) {
    emit(state.copyWith(address: address));
  }

  Future<void> placeOrder({String? paymentMethod}) async {
    final pid = projectId;
    final draftId = state.draftOrder?.id;
    if (pid == null || draftId == null || state.isEmpty) {
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: 'Cannot place an empty order',
      ));
      return;
    }

    final wilayaCode = state.selectedWilayaCode ?? 35;
    emit(state.copyWith(
      status: OrdersStatus.loading,
      clearError: true,
      clearLastPlacedOrderId: true,
    ));
    try {
      final updated = await _deliveryRepository.placeOrder(
        draftId,
        wilayaCode,
        state.address.trim(),
        state.deliveryMethod,
        paymentMethod,
        communeId: state.selectedCommuneId,
      );
      if (updated == 0) {
        throw StateError('Order $draftId was not updated');
      }

      final history = await _deliveryRepository.getOrderHistory(pid);
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.success,
        clearDraftOrder: true,
        items: const [],
        orderHistory: history,
        lastPlacedOrderId: draftId,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: OrdersStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void clearLastPlacedOrderId() {
    if (state.lastPlacedOrderId == null) return;
    emit(state.copyWith(clearLastPlacedOrderId: true));
  }
}
