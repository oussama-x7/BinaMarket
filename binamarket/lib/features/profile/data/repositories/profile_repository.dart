import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';

class ProfileRepository {
  final DbHelper _dbHelper;

  ProfileRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<List<UserModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.users,
      orderBy: '${UserCols.id} DESC',
    );
    return rows.map(UserModel.fromMap).toList();
  }

  Future<UserModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.users,
      where: '${UserCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<int> insert(UserModel user) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.users, user.toMap());
  }

  Future<int> update(UserModel user) async {
    if (user.id == null) {
      throw ArgumentError('UserModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.users,
      user.toMap(),
      where: '${UserCols.id} = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.users,
      where: '${UserCols.id} = ?',
      whereArgs: [id],
    );
  }
}
