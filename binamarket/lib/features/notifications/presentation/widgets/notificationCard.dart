import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class NotificationCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String? badgeText;
  final Color badgeBgColor;
  final Color badgeTextColor;
  final String? subtitle;
  final Color? subtitleColor;
  final String message;
  final String? budgetLabel;
  final String? budgetAmount;
  final String timestamp;
  final IconData timestampIcon;
  final String actionLabel;
  final IconData? actionIcon;
  final bool actionIsFilled;
  final Color actionColor;
  final bool isUnread;
  final VoidCallback onTapCard;
  final VoidCallback onTapAction;

  const NotificationCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    this.badgeText,
    this.badgeBgColor = AppColors.surfaceHigh,
    this.badgeTextColor = AppColors.casbah,
    this.subtitle,
    this.subtitleColor,
    required this.message,
    this.budgetLabel,
    this.budgetAmount,
    required this.timestamp,
    this.timestampIcon = Icons.schedule,
    required this.actionLabel,
    this.actionIcon,
    this.actionIsFilled = false,
    this.actionColor = AppColors.casbah,
    required this.isUnread,
    required this.onTapCard,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTapCard,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                                fontSize: 16,
                              ),
                            ),
                            if (badgeText != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeBgColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  badgeText!,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: badgeTextColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 5, left: 6),
                          decoration: BoxDecoration(
                            color: AppColors.terracotta,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.terracotta.withValues(
                                  alpha: 0.45,
                                ),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: textTheme.labelMedium?.copyWith(
                        color: subtitleColor ?? AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                      height: 1.4,
                    ),
                  ),
                  if (budgetLabel != null && budgetAmount != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              budgetLabel!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            budgetAmount!,
                            style: textTheme.labelMedium?.copyWith(
                              color: const Color(0xFF825422),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              timestampIcon,
                              size: 14,
                              color: AppColors.outline,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                timestamp,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.outline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onTapAction,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: actionIsFilled
                                ? actionColor
                                : AppColors.surfaceLow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                actionLabel,
                                style: textTheme.labelSmall?.copyWith(
                                  color: actionIsFilled
                                      ? AppColors.white
                                      : actionColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (actionIcon != null) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  actionIcon,
                                  size: 14,
                                  color: actionIsFilled
                                      ? AppColors.white
                                      : actionColor,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
