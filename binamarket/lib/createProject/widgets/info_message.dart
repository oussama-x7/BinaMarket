import 'package:flutter/material.dart';

import '../../app_colors.dart';

class InfoMessage extends StatelessWidget {
  const InfoMessage({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: AppColors.navy.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, color: AppColors.navy, size: 18),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            'Nous estimons le coût et répartissons votre budget par étape selon un barème indicatif, sans prix fournisseur en temps réel.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );
}

class InlineStatusMessage extends StatelessWidget {
  const InlineStatusMessage({
    super.key,
    required this.message,
    required this.color,
  });

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        color == AppColors.textSecondary
            ? Icons.info_outline_rounded
            : Icons.error_outline_rounded,
        size: 16,
        color: color,
      ),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          message,
          style: TextStyle(color: color, fontSize: 10, height: 1.4),
        ),
      ),
    ],
  );
}
