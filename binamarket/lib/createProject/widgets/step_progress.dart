import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

class StepProgress extends StatelessWidget {
  const StepProgress({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 15,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text(
              'STEP 1 OF 2',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            Text(
              '50% completed',
              style: TextStyle(
                color: AppColors.primaryDark.withValues(alpha: 0.92),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: const LinearProgressIndicator(
            value: 0.5,
            minHeight: 6,
            backgroundColor: AppColors.beige,
            color: AppColors.primary,
          ),
        ),
      ],
    ),
  );
}

class DecorativeSeparator extends StatelessWidget {
  const DecorativeSeparator({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: AppColors.divider, height: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Icon(
          Icons.foundation_rounded,
          size: 15,
          color: AppColors.gold.withValues(alpha: 0.9),
        ),
      ),
      const Expanded(child: Divider(color: AppColors.divider, height: 1)),
    ],
  );
}
