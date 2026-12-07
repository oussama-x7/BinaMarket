import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/notifications/presentation/widgets/notificationFilterBar.dart';

enum NotificationCategory { quotesOrders, experts, site }

enum NotificationSection { today, yesterday, thisWeek }

class NotificationItem {
  final String id;
  final NotificationCategory category;
  final NotificationSection section;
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
  bool isUnread;

  NotificationItem({
    required this.id,
    required this.category,
    required this.section,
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
    this.isUnread = false,
  });
}

class NotificationLogic extends ChangeNotifier {
  String _selectedFilter = 'all';

  final List<NotificationItem> _items = [
    NotificationItem(
      id: '1',
      category: NotificationCategory.quotesOrders,
      section: NotificationSection.today,
      icon: Icons.verified_user,
      iconColor: AppColors.casbah,
      iconBgColor: AppColors.surfaceLow,
      title: 'Quote Approved',
      badgeText: '#DEV-2024-88',
      badgeBgColor: AppColors.surfaceHigh,
      badgeTextColor: AppColors.casbah,
      subtitle: 'Matériaux Mitidja & Fils',
      subtitleColor: AppColors.primary,
      message: 'Your order of 420 bags of CPJ 42.5 Cement has been accepted. Dispatch scheduled tomorrow at 08:30 to Zemmouri (Lot B-14).',
      timestamp: '25 min ago',
      actionLabel: 'Delivery Note',
      actionIcon: Icons.arrow_forward,
      actionColor: AppColors.casbah,
      isUnread: true,
    ),
    NotificationItem(
      id: '2',
      category: NotificationCategory.experts,
      section: NotificationSection.today,
      icon: Icons.architecture,
      iconColor: AppColors.terracotta,
      iconBgColor: const Color(0xFFFFDBCD),
      title: 'DPA Report Annotated',
      badgeText: 'CTC Approved',
      badgeBgColor: AppColors.ochreFixed,
      badgeTextColor: const Color(0xFF2C1600),
      subtitle: 'Amine Kaci • DPA Architect',
      subtitleColor: const Color(0xFF825422),
      message: 'The architect annotated your site plans for Villa Boumerdès and attached the technical compliance sheets.',
      timestamp: '2 hours ago',
      actionLabel: 'View (PDF)',
      actionIcon: Icons.picture_as_pdf,
      actionIsFilled: true,
      actionColor: AppColors.terracotta,
      isUnread: true,
    ),
    NotificationItem(
      id: '3',
      category: NotificationCategory.site,
      section: NotificationSection.yesterday,
      icon: Icons.local_shipping,
      iconColor: AppColors.primary,
      iconBgColor: AppColors.surfaceContainer,
      title: 'Delivery Unloaded',
      badgeText: 'Received',
      badgeBgColor: AppColors.surfaceContainer,
      badgeTextColor: AppColors.muted,
      message: '45 m³ of washed quarry sand were received and inspected on site by the head mason.',
      budgetLabel: 'Charged to Structural Work:',
      budgetAmount: '126,000 DA',
      timestamp: 'Yesterday at 16:45',
      actionLabel: 'Slip Details',
      actionIcon: Icons.chevron_right,
      actionColor: AppColors.casbah,
      isUnread: false,
    ),
    NotificationItem(
      id: '4',
      category: NotificationCategory.quotesOrders,
      section: NotificationSection.yesterday,
      icon: Icons.trending_down,
      iconColor: const Color(0xFF825422),
      iconBgColor: AppColors.ochreFixed,
      title: 'Price Alert • Rebar Steel',
      badgeText: '-4% Discount',
      badgeBgColor: AppColors.ochreFixed,
      badgeTextColor: const Color(0xFF2C1600),
      subtitle: 'Comptoir Métallurgique El-Harrach',
      subtitleColor: const Color(0xFF825422),
      message: 'Price adjustment on FeE500 Ø12mm deformed steel bars for orders over 5 tonnes.',
      timestamp: 'Yesterday at 11:20',
      actionLabel: 'Compare Prices',
      actionIcon: Icons.open_in_new,
      actionColor: const Color(0xFF825422),
      isUnread: false,
    ),
    NotificationItem(
      id: '5',
      category: NotificationCategory.experts,
      section: NotificationSection.thisWeek,
      icon: Icons.construction,
      iconColor: AppColors.casbah,
      iconBgColor: AppColors.surfaceHigh,
      title: 'Site Visit Scheduled',
      badgeText: 'Confirmed',
      badgeBgColor: AppColors.surfaceLow,
      badgeTextColor: AppColors.primary,
      subtitle: 'Yacine Benali • Civil Engineer',
      subtitleColor: AppColors.primary,
      message: 'Soil inspection and ground-beam reinforcement check confirmed for Thursday, June 20 at 10:00.',
      timestamp: 'June 14, 2024',
      timestampIcon: Icons.calendar_today,
      actionLabel: 'Add to Calendar',
      actionIcon: Icons.event,
      actionColor: AppColors.casbah,
      isUnread: false,
    ),
  ];

  String get selectedFilter => _selectedFilter;

  int get unreadCount => _items.where((item) => item.isUnread).length;

  List<NotificationFilterItem> get filters => [
    NotificationFilterItem(id: 'all', label: 'All', count: _items.length),
    const NotificationFilterItem(
      id: 'quotes',
      label: 'Quetes & Orders',
      icon: Icons.receipt_long,
    ),
    const NotificationFilterItem(
      id: 'experts',
      label: 'DPA/CTC Experts',
      icon: Icons.engineering,
    ),
    const NotificationFilterItem(
      id: 'site',
      label: 'Site',
      icon: Icons.foundation,
    ),
  ];

  List<NotificationItem> get filteredItems {
    switch (_selectedFilter) {
      case 'quotes':
        return _items
            .where((i) => i.category == NotificationCategory.quotesOrders)
            .toList();
      case 'experts':
        return _items
            .where((i) => i.category == NotificationCategory.experts)
            .toList();
      case 'site':
        return _items
            .where((i) => i.category == NotificationCategory.site)
            .toList();
      case 'all':
      default:
        return List.unmodifiable(_items);
    }
  }

  List<NotificationItem> itemsForSection(NotificationSection section) {
    return filteredItems.where((i) => i.section == section).toList();
  }

  void setFilter(String filterId) {
    if (_selectedFilter == filterId) return;
    _selectedFilter = filterId;
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1 || !_items[index].isUnread) return;
    _items[index].isUnread = false;
    notifyListeners();
  }

  void markAllAsRead() {
    bool changed = false;
    for (final item in _items) {
      if (item.isUnread) {
        item.isUnread = false;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}
