import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/budget_calculator.dart';
import '../business_logic/project_tracking_helpers.dart';

class BudgetAlert extends StatelessWidget {
  const BudgetAlert({
    super.key,
    required this.alert,
  });

  final BudgetAlertInfo? alert;

  @override
  Widget build(BuildContext context) {
    final BudgetAlertInfo? alertInfo = alert;
    if (alertInfo == null) return const SizedBox.shrink();
    final phase = alertInfo.phase;
    final bool exceeded = alertInfo.isOverBudget;
    final Color color = exceeded ? AppColors.error : AppColors.warning;
    final int percent = alertInfo.spentPercent;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            exceeded
                ? Icons.error_outline_rounded
                : Icons.warning_amber_rounded,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              phase.name +
                  (exceeded
                      ? ' has exceeded its allocated budget by ${ProjectTrackingHelpers.formatAmount(alertInfo.overBudgetAmountDa)}.'
                      : ' is approaching $percent% of its allocated budget.'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
