import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/budget_calculator.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class BudgetSummary extends StatelessWidget {
  const BudgetSummary({
    super.key,
    required this.project,
    required this.spent,
    required this.spentPercent,
    required this.remaining,
    required this.status,
  });

  final TrackedProject project;
  final int spent;
  final int spentPercent;
  final int remaining;
  final ProjectBudgetStatus status;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool wide = constraints.maxWidth >= 700;
      final double gap = 10;
      final double itemWidth = (constraints.maxWidth - gap * 2) / 3;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              _MetricCard(
                width: itemWidth,
                label: 'Total Budget',
                amount: project.totalBudgetDa,
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.navy,
              ),
              _MetricCard(
                width: itemWidth,
                label: 'Amount Spent',
                amount: spent,
                subtitle: project.totalBudgetDa <= 0
                    ? null
                    : '$spentPercent% of total',
                icon: Icons.payments_outlined,
                color: AppColors.primary,
              ),
              _MetricCard(
                width: itemWidth,
                label: 'Remaining',
                amount: remaining,
                icon: Icons.savings_outlined,
                color: remaining < 0 ? AppColors.error : AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: wide
                ? Row(
                    children: [
                      Expanded(
                        child: _Estimate(status: status, project: project),
                      ),
                      const SizedBox(width: 24),
                      _BudgetStatusChip(status: status),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Estimate(status: status, project: project),
                      const SizedBox(height: 10),
                      _BudgetStatusChip(status: status),
                    ],
                  ),
          ),
        ],
      );
    },
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  final double width;
  final String label;
  final int amount;
  final IconData icon;
  final Color color;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Container(
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              ProjectTrackingHelpers.formatAmount(amount),
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10.5,
              ),
            ),
        ],
      ),
    ),
  );
}

class _Estimate extends StatelessWidget {
  const _Estimate({required this.status, required this.project});
  final ProjectBudgetStatus status;
  final TrackedProject project;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Estimated Budget',
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        '${ProjectTrackingHelpers.formatAmount(project.estimatedMinDa)
                .replaceFirst(' DA', '')} - ${ProjectTrackingHelpers.formatAmount(project.estimatedMaxDa)}',
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _BudgetStatusChip extends StatelessWidget {
  const _BudgetStatusChip({required this.status});
  final ProjectBudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      ProjectBudgetStatus.withinBudget => ('Within Budget', AppColors.success),
      ProjectBudgetStatus.warning => ('Budget Warning', AppColors.warning),
      ProjectBudgetStatus.overBudget => ('Over Budget', AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
