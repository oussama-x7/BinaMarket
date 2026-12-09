import 'package:equatable/equatable.dart';

import 'package:binamarket/features/notifications/data/models/notification_model.dart';

enum NotificationsStatus { initial, loading, success, failure }

enum NotificationsErrorCode { none, loadFailed, updateFailed }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final NotificationsErrorCode errorCode;
  final int? userId;
  final List<NotificationModel> items;
  final int unreadCount;
  final String selectedFilter;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.errorCode = NotificationsErrorCode.none,
    this.userId,
    this.items = const [],
    this.unreadCount = 0,
    this.selectedFilter = 'all',
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    NotificationsErrorCode? errorCode,
    int? userId,
    List<NotificationModel>? items,
    int? unreadCount,
    String? selectedFilter,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }

  @override
  List<Object?> get props => [
        status,
        errorCode,
        userId,
        items.map((i) => '${i.id}:${i.isRead}').toList(),
        unreadCount,
        selectedFilter,
      ];
}
