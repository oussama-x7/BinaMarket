import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'pressable_scale.dart';

/// Pill with a "-" button, the current quantity and a "+" button.
/// Pass `null` for [onDecrease] / [onIncrease] to disable a button.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.valueText,
    required this.onDecrease,
    required this.onIncrease,
    this.decreaseLabel = 'Diminuer',
    this.increaseLabel = 'Augmenter',
  });

  final String valueText;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String decreaseLabel;
  final String increaseLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            label: decreaseLabel,
            icon: Icons.remove,
            background: AppColors.surfaceContainer,
            foreground: AppColors.onSurface,
            onTap: onDecrease,
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                valueText,
                textAlign: TextAlign.center,
                style: AppText.labelLg.copyWith(color: AppColors.onSurface),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _StepButton(
            label: increaseLabel,
            icon: Icons.add,
            background: AppColors.primaryContainer,
            foreground: AppColors.onPrimary,
            onTap: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      label: label,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: PressableScale(
          onTap: onTap,
          pressedScale: 0.92,
          child: Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(color: background, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: foreground),
          ),
        ),
      ),
    );
  }
}
