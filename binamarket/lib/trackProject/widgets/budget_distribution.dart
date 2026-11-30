import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/budget_calculator.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class BudgetDistribution extends StatelessWidget {
  const BudgetDistribution({
    super.key,
    required this.phases,
    required this.onCalculateMaterials,
  });

  final List<PhaseBudgetSnapshot> phases;
  final VoidCallback onCalculateMaterials;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < phases.length; index++) ...[
        _PhaseBudgetRow(
          summary: phases[index],
        ),
        if (index != phases.length - 1) const SizedBox(height: 8),
      ],
      const SizedBox(height: 18),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onCalculateMaterials,
          icon: const Icon(Icons.calculate_outlined),
          label: const Text('Calculate Material Requirements'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            side: const BorderSide(color: AppColors.primaryLight),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ),
    ],
  );
}

class _PhaseBudgetRow extends StatelessWidget {
  const _PhaseBudgetRow({
    required this.summary,
  });
  final PhaseBudgetSnapshot summary;

  @override
  Widget build(BuildContext context) {
    final ConstructionPhase phase = summary.phase;
    final int spent = summary.spentDa;
    final int left = summary.remainingDa;
    final bool active = phase.status == ConstructionPhaseStatus.inProgress;
    final double progress = summary.spentRatio.clamp(0, 1);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  phase.name,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '${phase.budgetPercentage}%',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  ProjectTrackingHelpers.formatAmount(phase.allocatedBudgetDa),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Spent ${ProjectTrackingHelpers.formatAmount(spent)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.beige.withValues(alpha: 0.65),
              valueColor: AlwaysStoppedAnimation<Color>(
                active ? AppColors.primary : AppColors.navyLight,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            left < 0
                ? '${ProjectTrackingHelpers.formatAmount(left.abs())} over allocation'
                : '${ProjectTrackingHelpers.formatAmount(left)} remaining',
            style: TextStyle(
              color: left < 0 ? AppColors.error : AppColors.textSecondary,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}
