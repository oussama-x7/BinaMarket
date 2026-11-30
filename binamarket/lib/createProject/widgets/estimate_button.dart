import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

class EstimateButton extends StatelessWidget {
  const EstimateButton({
    super.key,
    required this.enabled,
    required this.isLoading,
    required this.onPressed,
  });

  final bool enabled;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: enabled ? 1 : 0.995,
    duration: const Duration(milliseconds: 140),
    child: SizedBox(
      height: 53,
      width: double.infinity,
      child: FilledButton(
        onPressed: enabled && !isLoading ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textLight,
          disabledBackgroundColor: AppColors.beige,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: enabled ? 2 : 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? const Row(
                  key: ValueKey<String>('loading'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.textLight,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('Calculating…'),
                  ],
                )
              : const Row(
                  key: ValueKey<String>('estimate'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Estimate My Project'),
                    SizedBox(width: 9),
                    Icon(Icons.arrow_forward_rounded, size: 19),
                  ],
                ),
        ),
      ),
    ),
  );
}
