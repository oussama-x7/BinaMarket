import 'package:binamarket/features/delivery/logic/livraisonLogic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LivraisonLogic', () {
    late LivraisonLogic logic;

    setUp(() {
      logic = LivraisonLogic();
    });

    tearDown(() {
      logic.dispose();
    });

    test('starts with the HTML cart totals and budget', () {
      expect(logic.materialsSubtotal, 651000);
      expect(logic.deliveryCost, 24000);
      expect(logic.orderTotal, 675000);
      expect(logic.remainingBudget, 1985000);
      expect(logic.remainingBudgetRatio, closeTo(0.41, 0.001));
    });

    test('updates totals when quantity and delivery method change', () {
      final cement = logic.items.first;
      logic.decreaseQuantity(cement);

      expect(logic.materialsSubtotal, 649750);
      expect(logic.orderTotal, 673750);

      logic.selectDeliveryMethod(DeliveryMethod.pickup);
      expect(logic.deliveryCost, 0);
      expect(logic.orderTotal, 649750);

      logic.increaseQuantity(cement);
      expect(logic.orderTotal, 651000);
    });

    test('does not confirm an empty cart', () {
      for (final item in logic.items) {
        while (item.quantity > 0) {
          logic.decreaseQuantity(item);
        }
      }

      expect(logic.isEmpty, isTrue);
      logic.confirmOrder();
      expect(logic.isOrderConfirmed, isFalse);
    });
  });
}
