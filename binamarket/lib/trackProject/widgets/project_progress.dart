import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/project_tracking_helpers.dart';

class ProjectProgress extends StatelessWidget {
  const ProjectProgress({
    super.key,
    required this.summary,
  });

  final ProjectProgressSummary summary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Overall Progress',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${summary.overallPercent}%',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: summary.overall.clamp(0, 1),
            minHeight: 10,
            backgroundColor: AppColors.beige.withValues(alpha: 0.7),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            _ProgressLegend(
              label: 'Validated',
              value: summary.completedPercent,
              color: AppColors.success,
            ),
            _ProgressLegend(
              label: 'In progress',
              value: summary.inProgressPercent,
              color: AppColors.primary,
            ),
            _ProgressLegend(
              label: 'Remaining',
              value: summary.remainingPercent,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ],
    ),
  );
}

class _ProgressLegend extends StatelessWidget {
  const _ProgressLegend({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(
        '$label $value%',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    ],
  );
}
