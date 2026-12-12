import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class MaterialOrders extends StatelessWidget {
  const MaterialOrders({
    super.key,
    required this.orders,
    required this.onOrderTap,
  });

  final List<MaterialOrder> orders;
  final ValueChanged<MaterialOrder> onOrderTap;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const _EmptyListMessage(message: 'No material orders yet.');
    }
    return Column(
      children: [
        for (final MaterialOrder order in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => onOrderTap(order),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.beige.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.id}  ·  ${order.materialName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.supplier}  ·  Due ${ProjectTrackingHelpers.formatDate(
                                    order.expectedDelivery,
                                  )}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _OrderStatus(status: order.status),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _OrderStatus extends StatelessWidget {
  const _OrderStatus({required this.status});
  final MaterialOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      MaterialOrderStatus.pending => ('Pending', AppColors.warning),
      MaterialOrderStatus.confirmed => ('Confirmed', AppColors.navyLight),
      MaterialOrderStatus.inDelivery => ('In Delivery', AppColors.primary),
      MaterialOrderStatus.delivered => ('Delivered', AppColors.success),
      MaterialOrderStatus.cancelled => ('Cancelled', AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyListMessage extends StatelessWidget {
  const _EmptyListMessage({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
    ),
  );
}
