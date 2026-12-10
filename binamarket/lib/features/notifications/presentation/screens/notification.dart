import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/notifications/data/models/notification_model.dart';
import 'package:binamarket/features/notifications/logic/notificationLogic.dart';
import 'package:binamarket/features/notifications/logic/notifications_cubit.dart';
import 'package:binamarket/features/notifications/logic/notifications_state.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationCard.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationFilterBar.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationSectionHeader.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  NotificationSection _sectionFor(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return NotificationSection.today;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff <= 0) return NotificationSection.today;
    if (diff == 1) return NotificationSection.yesterday;
    return NotificationSection.thisWeek;
  }

  NotificationItem _toUiItem(BuildContext context, NotificationModel m) {
    final l10n = AppLocalizations.of(context);
    final NotificationCategory category;
    final IconData icon;
    final Color iconColor;
    final Color iconBg;
    final String actionLabel;
    switch (m.type) {
      case NotificationTypes.experts:
        category = NotificationCategory.experts;
        icon = Icons.architecture;
        iconColor = AppColors.terracotta;
        iconBg = const Color(0xFFFFDBCD);
        actionLabel = l10n.notifActionView;
      case NotificationTypes.site:
        category = NotificationCategory.site;
        icon = Icons.local_shipping;
        iconColor = AppColors.primary;
        iconBg = AppColors.surfaceContainer;
        actionLabel = l10n.notifActionSlipDetails;
      case NotificationTypes.quotesOrders:
      default:
        category = NotificationCategory.quotesOrders;
        icon = Icons.verified_user;
        iconColor = AppColors.casbah;
        iconBg = AppColors.surfaceLow;
        actionLabel = l10n.notifActionDetails;
    }

    final parsedDate = DateTime.tryParse(m.createdAt);
    final timestamp = parsedDate != null
        ? DisplayLabels.formatShortDate(context, parsedDate)
        : m.createdAt.split('T').first;

    return NotificationItem(
      id: (m.id ?? 0).toString(),
      category: category,
      section: _sectionFor(m.createdAt),
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBg,
      title: m.title,
      message: m.body ?? '',
      timestamp: timestamp,
      actionLabel: actionLabel,
      isUnread: !m.isRead,
    );
  }

  void _onActionTap(BuildContext context, NotificationItem item) {
    final id = int.tryParse(item.id);
    if (id != null && id > 0) {
      context.read<NotificationsCubit>().markAsRead(id);
    }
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
    final l10n = AppLocalizations.of(context);
    final filters = [
      NotificationFilterItem(id: 'all', label: l10n.notifFilterAll),
      NotificationFilterItem(
        id: 'quotesOrders',
        label: l10n.notifFilterQuotesOrders,
        icon: Icons.receipt_long,
      ),
      NotificationFilterItem(
        id: 'experts',
        label: l10n.notifFilterExperts,
        icon: Icons.engineering,
      ),
      NotificationFilterItem(
        id: 'site',
        label: l10n.notifFilterSite,
        icon: Icons.construction,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            final cubit = context.read<NotificationsCubit>();
            if (state.status == NotificationsStatus.loading &&
                state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final unread = state.unreadCount;
            final uiItems = state.items
                .map((m) => _toUiItem(context, m))
                .where((item) {
              if (state.selectedFilter == 'all') return true;
              return item.category.name == state.selectedFilter;
            }).toList();

            final todayItems = uiItems
                .where((i) => i.section == NotificationSection.today)
                .toList();
            final yesterdayItems = uiItems
                .where((i) => i.section == NotificationSection.yesterday)
                .toList();
            final weekItems = uiItems
                .where((i) => i.section == NotificationSection.thisWeek)
                .toList();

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
                              l10n.notifTitle,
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
                                unread > 0
                                    ? l10n.notifUnreadCount(unread)
                                    : l10n.notifUpToDate,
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
                          onTap: unread > 0 ? cubit.markAllAsRead : null,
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
                                  unread > 0 ? l10n.notifMarkAll : l10n.notifAllRead,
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
                    filters: filters,
                    selectedFilterId: state.selectedFilter,
                    onSelectFilter: cubit.setFilter,
                  ),

                  const SizedBox(height: 16),

                  // Grouped feed
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (todayItems.isNotEmpty)
                          ..._buildSection(context, l10n.notifSectionToday, todayItems),
                        if (yesterdayItems.isNotEmpty)
                          ..._buildSection(context, l10n.notifSectionYesterday, yesterdayItems),
                        if (weekItems.isNotEmpty)
                          ..._buildSection(context, l10n.notifSectionThisWeek, weekItems),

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
                                      TextSpan(
                                        text: l10n.notifSyncNotePrefix,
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

  List<Widget> _buildSection(
    BuildContext context,
    String title,
    List<NotificationItem> items,
  ) {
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
            onTapCard: () {
              final id = int.tryParse(item.id);
              if (id != null && id > 0) {
                context.read<NotificationsCubit>().markAsRead(id);
              }
            },
            onTapAction: () => _onActionTap(context, item),
          ),
        ),
      ),
      const SizedBox(height: 8),
    ];
  }
}
