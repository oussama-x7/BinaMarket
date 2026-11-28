// ignore_for_file: file_names

import 'package:flutter/foundation.dart';

enum DeliveryMethod { direct, pickup }

class CartItem {
  CartItem({
    required this.name,
    required this.price,
    required this.unit,
    required this.quantityLabel,
    required this.quantity,
  });

  final String name;
  final int price;
  final String unit;
  final String quantityLabel;
  int quantity;

  int get total => price * quantity;
}

class LivraisonLogic extends ChangeNotifier {
  static const int deliveryPrice = 24000;
  static const int _initialOrderTotal = 675000;
  static const int _remainingBudgetAfterInitialOrder = 1985000;
  static const double _initialRemainingBudgetRatio = 0.41;
  static const int _budgetBeforeInitialOrder =
      _initialOrderTotal + _remainingBudgetAfterInitialOrder;
  static const double _budgetTotal =
      _remainingBudgetAfterInitialOrder / _initialRemainingBudgetRatio;

  final List<CartItem> _items = [
    CartItem(
      name: 'Ciment CPJ 42.5 (50 kg)',
      price: 1250,
      unit: 'sac',
      quantityLabel: 'Quantité requise',
      quantity: 420,
    ),
    CartItem(
      name: 'Sable lavé de carrière (0/4)',
      price: 2800,
      unit: 'm³',
      quantityLabel: 'Volume de chargement',
      quantity: 45,
    ),
  ];

  DeliveryMethod _deliveryMethod = DeliveryMethod.direct;
  bool _isOrderConfirmed = false;

  List<CartItem> get items =>
      List.unmodifiable(_items.where((item) => item.quantity > 0));
  DeliveryMethod get deliveryMethod => _deliveryMethod;
  bool get isOrderConfirmed => _isOrderConfirmed;
  bool get isEmpty => items.isEmpty;
  int get itemCount => items.length;
  int get materialsSubtotal =>
      items.fold(0, (total, item) => total + item.total);
  int get deliveryCost =>
      _deliveryMethod == DeliveryMethod.direct ? deliveryPrice : 0;
  int get orderTotal => materialsSubtotal + deliveryCost;

  int get remainingBudget => (_budgetBeforeInitialOrder - orderTotal)
      .clamp(0, _budgetTotal.toInt())
      .toInt();
  double get remainingBudgetRatio =>
      (remainingBudget / _budgetTotal).clamp(0.0, 1.0).toDouble();

  String get orderNumber => '#BM-8942';

  void increaseQuantity(CartItem item) {
    item.quantity++;
    _isOrderConfirmed = false;
    notifyListeners();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity == 0) return;
    item.quantity--;
    _isOrderConfirmed = false;
    notifyListeners();
  }

  void selectDeliveryMethod(DeliveryMethod method) {
    if (_deliveryMethod == method) return;
    _deliveryMethod = method;
    _isOrderConfirmed = false;
    notifyListeners();
  }

  void confirmOrder() {
    if (isEmpty) return;
    _isOrderConfirmed = true;
    notifyListeners();
  }
}
