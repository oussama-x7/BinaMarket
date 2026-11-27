import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Fixed header: property selector, "35 W" badge, notifications and avatar.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key});

  /// Height of the bar without the status-bar inset (`h-16`).
  static const double contentHeight = 64;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return DecoratedBox(
      decoration: const BoxDecoration(boxShadow: AppShadows.header),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: AppColors.surface85,
            padding: EdgeInsets.only(top: topInset),
            child: SizedBox(
              height: contentHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(child: _PropertySelector()),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        _NotificationButton(),
                        SizedBox(width: 8),
                        _ProfileAvatar(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PropertySelector extends StatelessWidget {
  const _PropertySelector();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_outlined,
                    size: 20, color: AppColors.primaryContainer),
                const SizedBox(width: 8),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      'Villa – Boumerdès',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more,
                    size: 16, color: AppColors.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.secondaryFixed,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            '35 W',
            style: AppText.labelSm.copyWith(
              color: AppColors.onSecondaryFixed,
              letterSpacing: 0.25, // tracking-wide (0.025em of 10px)
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notifications',
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.notifications_none,
                size: 22, color: AppColors.onSurfaceVariant),
            // 8px dot with a 2px surface-coloured ring (ring-2 ring-surface).
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 12,
                height: 12,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.tertiaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: AppShadows.sm,
      ),
      child: const Icon(Icons.person, size: 18, color: AppColors.onPrimary),
    );
  }
}
