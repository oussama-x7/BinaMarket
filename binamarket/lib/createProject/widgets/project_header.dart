import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

class ProjectHeader extends StatelessWidget {
  const ProjectHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _CircleIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: 'Back',
        onPressed: onBack,
      ),
      const SizedBox(width: 13),
      const Expanded(
        child: Text(
          'New Project',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
      ),
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.divider.withValues(alpha: 0.8)),
        ),
        child: const Icon(
          Icons.person_outline_rounded,
          size: 21,
          color: AppColors.navy,
        ),
      ),
    ],
  );
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onPressed,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Tooltip(
          message: tooltip,
          child: Icon(icon, color: AppColors.textPrimary, size: 20),
        ),
      ),
    ),
  );
}
