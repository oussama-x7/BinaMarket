import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgcolor;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final FontWeight? subtitleWeight;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const SettingsRow({
    super.key,
    required this.icon,
    this.iconColor = AppColors.primary,
    this.iconBgcolor = AppColors.surfaceContainer,
    required this.title,
    this.titleColor,
    this.subtitle,
    this.subtitleColor,
    this.subtitleWeight,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return (Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconBgcolor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: iconColor, size: 22),
                    ),
                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.headlineSmall?.copyWith(
                              fontSize: 17,
                              color: titleColor ?? AppColors.onSurface,
                            ),
                          ),

                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12,
                                color: subtitleColor ?? AppColors.muted,
                                fontWeight: subtitleWeight ?? FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    if (trailing != null) ...[
                      const SizedBox(width: 12),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),

            if (showDivider)
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: AppColors.surfaceLow,
              ),
          ],
        ),
      ),
    ));
  }
}
