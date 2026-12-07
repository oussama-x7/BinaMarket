import 'package:sqflite/sqflite.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/notifications/data/models/notification_model.dart';

class NotificationsRepository {
  final DbHelper _dbHelper;

  NotificationsRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<List<NotificationModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.notifications,
      orderBy: '${NotificationCols.id} DESC',
    );
    return rows.map(NotificationModel.fromMap).toList();
  }

  Future<NotificationModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.notifications,
      where: '${NotificationCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return NotificationModel.fromMap(rows.first);
  }

  Future<int> insert(NotificationModel notification) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.notifications, notification.toMap());
  }

  Future<int> update(NotificationModel notification) async {
    if (notification.id == null) {
      throw ArgumentError(
        'NotificationModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.notifications,
      notification.toMap(),
      where: '${NotificationCols.id} = ?',
      whereArgs: [notification.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.notifications,
      where: '${NotificationCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> getUnreadCount(int userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DbTables.notifications} '
      'WHERE ${NotificationCols.userId} = ? AND ${NotificationCols.isRead} = 0',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> markAsRead(int id) async {
    final db = await _dbHelper.database;
    return db.update(
      DbTables.notifications,
      {NotificationCols.isRead: 1},
      where: '${NotificationCols.id} = ?',
      whereArgs: [id],
    );
  }
}
