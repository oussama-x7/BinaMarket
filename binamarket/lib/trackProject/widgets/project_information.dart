import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../data/mock_project_data.dart';

class ProjectInformationCard extends StatelessWidget {
  const ProjectInformationCard({super.key, required this.project});

  final TrackedProject project;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.beige.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(Icons.location_on_outlined, color: AppColors.navy),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wilaya ${project.wilayaCode.toString().padLeft(2, '0')}${project.municipality.isEmpty
                      ? ' - ${project.wilaya}'
                      : ' - ${project.municipality}, ${project.wilaya}'}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            if (project.lotNumber != null) ...[
              const SizedBox(height: 3),
              Text(
                'Lot ${project.lotNumber!}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      if (project.surfaceAreaSquareMeters != null)
        Text(
          '${project.surfaceAreaSquareMeters} m²',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
    ],
  );
}
