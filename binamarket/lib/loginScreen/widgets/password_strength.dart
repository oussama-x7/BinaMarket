import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

/// Displays a strength level already calculated by the registration controller.
class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.level});

  /// 0 means empty; 1, 2, and 3 mean weak, medium, and strong.
  final int level;

  @override
  Widget build(BuildContext context) {
    if (level == 0) return const SizedBox.shrink();
    final String label = switch (level) {
      1 => 'Weak',
      2 => 'Medium',
      _ => 'Strong',
    };
    final Color strengthColor = switch (level) {
      1 => AppColors.error,
      2 => AppColors.warning,
      _ => AppColors.success,
    };
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Password strength',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    label,
                    key: ValueKey<String>(label),
                    style: TextStyle(
                      color: strengthColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: List<Widget>.generate(3, (int index) {
                final bool active = index < level;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOut,
                    height: 5,
                    margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                    decoration: BoxDecoration(
                      color: active
                          ? strengthColor
                          : AppColors.beige.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
