import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';

class ProfileRepository {
  final DbHelper _dbHelper;
  int? _activeUserId;

  ProfileRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  void clearActiveUser() {
    _activeUserId = null;
  }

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

  /// Idempotently returns the existing local user row (by email or first row),
  /// or creates the default cached profile row if the table is empty.
  Future<UserModel> getOrCreateDefaultUser({
    String name = 'Oussama Bouziane',
    String email = 'oussama.bouziane@ensia.edu.dz',
    String phone = '0553680175',
    int wilayaCode = 35,
    String address = 'Lot B-14, Zemmouri',
  }) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      if (_activeUserId != null) {
        final byActive = await txn.query(
          DbTables.users,
          where: '${UserCols.id} = ?',
          whereArgs: [_activeUserId],
          limit: 1,
        );
        if (byActive.isNotEmpty) {
          return UserModel.fromMap(byActive.first);
        }
      }
      final byEmail = await txn.query(
        DbTables.users,
        where: '${UserCols.email} = ?',
        whereArgs: [email],
        limit: 1,
      );
      if (byEmail.isNotEmpty) {
        return UserModel.fromMap(byEmail.first);
      }
      final anyRow = await txn.query(
        DbTables.users,
        orderBy: '${UserCols.id} ASC',
        limit: 1,
      );
      if (anyRow.isNotEmpty) {
        return UserModel.fromMap(anyRow.first);
      }
      final user = UserModel(
        name: name,
        email: email,
        phone: phone,
        wilayaCode: wilayaCode,
        address: address,
        createdAt: DateTime.now().toIso8601String(),
      );
      final id = await txn.insert(DbTables.users, user.toMap());
      return user.copyWith(id: id);
    });
  }

  /// Upserts the local cached profile after LoginScreen authentication.
  /// Never stores passwords.
  ///
  /// When [remoteId] is provided, each Firebase `uid` maps to its own local
  /// `users` row so projects, notifications, and profile fields stay isolated
  /// per account.
  Future<UserModel> upsertFromAuth({
    String? remoteId,
    required String name,
    required String contact,
    int? wilayaCode,
    int? communeId,
    String? photoUrl,
  }) async {
    final trimmedRemoteId = remoteId?.trim();
    final hasIncomingUid =
        trimmedRemoteId != null && trimmedRemoteId.isNotEmpty;
    final trimmedName = name.trim();
    final trimmedContact = contact.trim();
    final isEmail = trimmedContact.contains('@');

    if (hasIncomingUid) {
      final db = await _dbHelper.database;
      final rows = await db.query(
        DbTables.users,
        where: '${UserCols.remoteId} = ?',
        whereArgs: [trimmedRemoteId],
        limit: 1,
      );

      if (rows.isNotEmpty) {
        final existing = UserModel.fromMap(rows.first);
        final updated = existing.copyWith(
          remoteId: trimmedRemoteId,
          name: trimmedName.isNotEmpty ? trimmedName : existing.name,
          email: isEmail ? trimmedContact : existing.email,
          phone: (!isEmail && trimmedContact.isNotEmpty)
              ? trimmedContact
              : existing.phone,
          wilayaCode: wilayaCode ?? existing.wilayaCode,
          communeId: communeId ?? existing.communeId,
          profileImagePath: photoUrl ?? existing.profileImagePath,
        );
        await update(updated);
        _activeUserId = existing.id;
        return (await getById(existing.id!)) ?? updated;
      }

      final created = UserModel(
        remoteId: trimmedRemoteId,
        name: trimmedName.isNotEmpty ? trimmedName : 'BinaMarket User',
        email: isEmail ? trimmedContact : null,
        phone: (!isEmail && trimmedContact.isNotEmpty) ? trimmedContact : null,
        wilayaCode: wilayaCode,
        communeId: communeId,
        profileImagePath: photoUrl,
        createdAt: DateTime.now().toIso8601String(),
      );
      final newId = await insert(created);
      _activeUserId = newId;
      return (await getById(newId)) ?? created.copyWith(id: newId);
    }

    final existing = await getOrCreateDefaultUser();
    final updated = existing.copyWith(
      name: trimmedName.isNotEmpty ? trimmedName : existing.name,
      email: isEmail ? trimmedContact : existing.email,
      phone: (!isEmail && trimmedContact.isNotEmpty)
          ? trimmedContact
          : existing.phone,
      wilayaCode: wilayaCode ?? existing.wilayaCode,
      communeId: communeId ?? existing.communeId,
      profileImagePath: photoUrl ?? existing.profileImagePath,
    );
    await update(updated);
    _activeUserId = existing.id;
    return (await getById(existing.id!)) ?? updated;
  }
}
