import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Small rounded chip (status badges, step labels, city tags...).
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.letterSpacing,
    this.style,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final double? letterSpacing;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? AppText.labelSm).copyWith(
      color: foreground,
      letterSpacing: letterSpacing,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(child: Text(label, style: base)),
        ],
      ),
    );
  }
}
