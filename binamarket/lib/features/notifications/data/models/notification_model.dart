import 'package:binamarket/core/database/db_constants.dart';

class NotificationModel {
  final int? id;
  final int userId;
  final String title;
  final String? body;
  final String? type;
  final bool isRead;
  final String createdAt;

  const NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    this.body,
    this.type,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map[NotificationCols.id] as int?,
      userId: map[NotificationCols.userId] as int,
      title: map[NotificationCols.title] as String,
      body: map[NotificationCols.body] as String?,
      type: map[NotificationCols.type] as String?,
      isRead: (map[NotificationCols.isRead] as int? ?? 0) == 1,
      createdAt: map[NotificationCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) NotificationCols.id: id,
      NotificationCols.userId: userId,
      NotificationCols.title: title,
      NotificationCols.body: body,
      NotificationCols.type: type,
      NotificationCols.isRead: isRead ? 1 : 0,
      NotificationCols.createdAt: createdAt,
    };
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    String? type,
    bool? isRead,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
