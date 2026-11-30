import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

/// Primary action button with presentation-only loading and disabled states.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool canPress = enabled && !isLoading;
    return AnimatedScale(
      scale: canPress ? 1 : 0.99,
      duration: const Duration(milliseconds: 140),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          onPressed: canPress ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textLight,
            disabledBackgroundColor: AppColors.beige,
            disabledForegroundColor: AppColors.textSecondary,
            elevation: canPress ? 2 : 0,
            shadowColor: AppColors.primary.withValues(alpha: 0.22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: isLoading
                ? Row(
                    key: const ValueKey<String>('loading'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: canPress
                              ? AppColors.textLight
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Text('Please wait…'),
                    ],
                  )
                : Text(label, key: const ValueKey<String>('label')),
          ),
        ),
      ),
    );
  }
}
