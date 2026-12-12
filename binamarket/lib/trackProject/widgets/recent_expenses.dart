import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class RecentExpenses extends StatelessWidget {
  const RecentExpenses({
    super.key,
    required this.expenses,
    required this.phaseNameForId,
  });

  final List<ProjectExpense> expenses;
  final String Function(String id) phaseNameForId;

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'No expenses recorded yet.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (int index = 0; index < expenses.length; index++) ...[
            _ExpenseRow(
              expense: expenses[index],
              phaseName: phaseNameForId(expenses[index].phaseId),
            ),
            if (index != expenses.length - 1)
              const Divider(height: 1, indent: 14, endIndent: 14),
          ],
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense, required this.phaseName});
  final ProjectExpense expense;
  final String phaseName;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          color: AppColors.navy,
          size: 20,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$phaseName  ·  ${ProjectTrackingHelpers.formatDate(expense.date)}  ·  ${expense.category ?? 'Expense'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          ProjectTrackingHelpers.formatAmount(expense.amountDa),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
