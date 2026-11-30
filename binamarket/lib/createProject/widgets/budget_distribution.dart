import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

/// View data for a budget stage. Values and shares are prepared by the screen.
class BudgetDistributionItem {
  const BudgetDistributionItem({
    required this.title,
    required this.percentage,
    this.amountLabel,
  });

  final String title;
  final int percentage;
  final String? amountLabel;
}

class BudgetDistribution extends StatelessWidget {
  const BudgetDistribution({super.key, required this.items});

  final List<BudgetDistributionItem> items;

  @override
  Widget build(BuildContext context) => Row(
    children: items
        .map((BudgetDistributionItem item) {
          final bool isLast = item == items.last;
          return Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: isLast ? 0 : 8),
              child: _BudgetStageCard(item: item),
            ),
          );
        })
        .toList(growable: false),
  );
}

class _BudgetStageCard extends StatelessWidget {
  const _BudgetStageCard({required this.item});

  final BudgetDistributionItem item;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 78),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${item.percentage}%',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (item.amountLabel != null) ...[
          const SizedBox(height: 2),
          Text(
            item.amountLabel!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    ),
  );
}

/// French-style grouping for values already calculated by the business layer.
String formatBudgetAmount(int value) {
  final String digits = value.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(' ');
    buffer.write(digits[index]);
  }
  return '${value < 0 ? '-' : ''}${buffer.toString()}';
}
