import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/notifications/logic/notificationLogic.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationCard.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationFilterBar.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationSectionHeader.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = NotificationLogic();
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _onActionTap(NotificationItem item) {
    _logic.markAsRead(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text('${item.actionLabel}: ${item.title}'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _logic,
          builder: (context, _) {
            final unread = _logic.unreadCount;
            final todayItems = _logic.itemsForSection(
              NotificationSection.today,
            );
            final yesterdayItems = _logic.itemsForSection(
              NotificationSection.yesterday,
            );
            final weekItems = _logic.itemsForSection(
              NotificationSection.thisWeek,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header sub-bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Activities & Alerts',
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: unread > 0
                                    ? const Color(0xFF825422)
                                    : AppColors.surfaceHigh,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                unread > 0 ? '$unread unread' : 'Up to date',
                                style: textTheme.labelSmall?.copyWith(
                                  color: unread > 0
                                      ? AppColors.white
                                      : AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: unread > 0 ? _logic.markAllAsRead : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLow,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  unread > 0 ? Icons.done_all : Icons.check,
                                  size: 16,
                                  color: AppColors.casbah,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  unread > 0 ? 'Mark all' : 'All read',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.casbah,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Filter chips
                  NotificationFilterBar(
                    filters: _logic.filters,
                    selectedFilterId: _logic.selectedFilter,
                    onSelectFilter: _logic.setFilter,
                  ),

                  const SizedBox(height: 16),

                  // Grouped feed
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (todayItems.isNotEmpty)
                          ..._buildSection('Today', todayItems),
                        if (yesterdayItems.isNotEmpty)
                          ..._buildSection('Yesterday', yesterdayItems),
                        if (weekItems.isNotEmpty)
                          ..._buildSection('This Week', weekItems),

                        // Sync footer note
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLow,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.sync,
                                  size: 18,
                                  color: Color(0xFF825422),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.muted,
                                      height: 1.4,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'All your alerts and contract milestones are automatically synced with your site log ',
                                      ),
                                      TextSpan(
                                        text: 'Villa – Mila',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: AppColors.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildSection(String title, List<NotificationItem> items) {
    return [
      NotificationSectionHeader(title: title),
      const SizedBox(height: 12),
      ...items.map(
        (item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NotificationCard(
            icon: item.icon,
            iconColor: item.iconColor,
            iconBgColor: item.iconBgColor,
            title: item.title,
            badgeText: item.badgeText,
            badgeBgColor: item.badgeBgColor,
            badgeTextColor: item.badgeTextColor,
            subtitle: item.subtitle,
            subtitleColor: item.subtitleColor,
            message: item.message,
            budgetLabel: item.budgetLabel,
            budgetAmount: item.budgetAmount,
            timestamp: item.timestamp,
            timestampIcon: item.timestampIcon,
            actionLabel: item.actionLabel,
            actionIcon: item.actionIcon,
            actionIsFilled: item.actionIsFilled,
            actionColor: item.actionColor,
            isUnread: item.isUnread,
            onTapCard: () => _logic.markAsRead(item.id),
            onTapAction: () => _onActionTap(item),
          ),
        ),
      ),
      const SizedBox(height: 8),
    ];
  }
}
