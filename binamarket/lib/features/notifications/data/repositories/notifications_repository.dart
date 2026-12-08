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

  Future<List<NotificationModel>> getByUser(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.notifications,
      where: '${NotificationCols.userId} = ?',
      whereArgs: [userId],
      orderBy: '${NotificationCols.id} DESC',
    );
    return rows.map(NotificationModel.fromMap).toList();
  }

  Future<int> markAllAsRead(int userId) async {
    final db = await _dbHelper.database;
    return db.update(
      DbTables.notifications,
      {NotificationCols.isRead: 1},
      where: '${NotificationCols.userId} = ? AND ${NotificationCols.isRead} = 0',
      whereArgs: [userId],
    );
  }

  /// Inserts a local notification (hook for future FCM / background handler).
  Future<int> insertLocal({
    required int userId,
    required String title,
    String? body,
    String? type,
  }) {
    return insert(
      NotificationModel(
        userId: userId,
        title: title,
        body: body,
        type: type,
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  /// Idempotently seeds demo notifications once if [userId] has none.
  // TODO: demo seed data; replace with backend/FCM notifications
  Future<void> seedDemoIfEmpty(int userId) async {
    final db = await _dbHelper.database;
    final existing = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DbTables.notifications} WHERE ${NotificationCols.userId} = ?',
            [userId],
          ),
        ) ??
        0;
    if (existing > 0) return;

    final now = DateTime.now();
    final batch = db.batch();
    final demos = [
      (
        'Quote Approved',
        'Your order of 420 bags of CPJ 42.5 Cement has been accepted. Dispatch scheduled tomorrow at 08:30 to Zemmouri (Lot B-14).',
        NotificationTypes.quotesOrders,
        1,
        now,
      ),
      (
        'DPA Report Annotated',
        'The architect annotated your site plans for Villa Boumerdès and attached the technical compliance sheets.',
        NotificationTypes.experts,
        1,
        now.subtract(const Duration(hours: 2)),
      ),
      (
        'Delivery Unloaded',
        '45 m³ of washed quarry sand were received and inspected on site by the head mason.',
        NotificationTypes.site,
        0,
        now.subtract(const Duration(days: 1)),
      ),
      (
        'Price Alert • Rebar Steel',
        'Price adjustment on FeE500 Ø12mm deformed steel bars for orders over 5 tonnes.',
        NotificationTypes.quotesOrders,
        0,
        now.subtract(const Duration(days: 1, hours: 5)),
      ),
      (
        'Site Visit Scheduled',
        'Soil inspection and ground-beam reinforcement check confirmed for Thursday, June 20 at 10:00.',
        NotificationTypes.experts,
        0,
        now.subtract(const Duration(days: 3)),
      ),
    ];

    for (final (title, body, type, isRead, ts) in demos) {
      batch.insert(DbTables.notifications, {
        NotificationCols.userId: userId,
        NotificationCols.title: title,
        NotificationCols.body: body,
        NotificationCols.type: type,
        NotificationCols.isRead: isRead,
        NotificationCols.createdAt: ts.toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }
}
