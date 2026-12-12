import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class ProjectPhaseCard extends StatelessWidget {
  const ProjectPhaseCard({
    super.key,
    required this.phase,
    required this.number,
    required this.spentDa,
    required this.progressPercent,
    required this.isLast,
    required this.onViewMaterials,
    required this.onMarkCompleted,
  });

  final ConstructionPhase phase;
  final int number;
  final int spentDa;
  final int progressPercent;
  final bool isLast;
  final VoidCallback onViewMaterials;
  final VoidCallback onMarkCompleted;

  @override
  Widget build(BuildContext context) {
    final bool current = phase.status == ConstructionPhaseStatus.inProgress;
    final Color tone = switch (phase.status) {
      ConstructionPhaseStatus.completed => AppColors.success,
      ConstructionPhaseStatus.inProgress => AppColors.primary,
      ConstructionPhaseStatus.upcoming => AppColors.textSecondary,
    };
    final String statusLabel = switch (phase.status) {
      ConstructionPhaseStatus.completed => 'Completed',
      ConstructionPhaseStatus.inProgress => 'In Progress',
      ConstructionPhaseStatus.upcoming => 'Upcoming',
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                    border: Border.all(color: tone.withValues(alpha: 0.38)),
                  ),
                  child: phase.status == ConstructionPhaseStatus.completed
                      ? Icon(Icons.check_rounded, size: 17, color: tone)
                      : Text(
                          number.toString(),
                          style: TextStyle(
                            color: tone,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: current
                    ? Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 5,
                    children: [
                      Text(
                        phase.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _StatusTag(label: statusLabel, color: tone),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    phase.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _phaseDates(phase),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        ProjectTrackingHelpers.formatAmount(
                          phase.allocatedBudgetDa,
                        ),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: phase.progress.clamp(0, 1),
                            minHeight: 6,
                            backgroundColor: AppColors.beige.withValues(
                              alpha: 0.65,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(tone),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$progressPercent%',
                        style: TextStyle(
                          color: tone,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (current) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${ProjectTrackingHelpers.formatAmount(spentDa)} spent • ${phase.deliveriesCount} deliveries',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onViewMaterials,
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            size: 17,
                          ),
                          label: const Text('View Materials'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.navy,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: onMarkCompleted,
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 17,
                          ),
                          label: const Text('Mark Completed'),
                          style: FilledButton.styleFrom(
                            foregroundColor: AppColors.success,
                            backgroundColor: AppColors.success.withValues(
                              alpha: 0.1,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _phaseDates(ConstructionPhase phase) {
    if (phase.startDate == null && phase.expectedCompletionDate == null) {
      return 'Dates not scheduled';
    }
    final start = phase.startDate == null
        ? 'Not started'
        : 'Started ${ProjectTrackingHelpers.formatDate(phase.startDate!)}';
    final finish = phase.expectedCompletionDate == null
        ? 'Completion date pending'
        : 'Expected ${ProjectTrackingHelpers.formatDate(phase.expectedCompletionDate!)}';
    return '$start  ·  $finish';
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
