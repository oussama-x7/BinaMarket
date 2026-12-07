import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';

class PremiumRepository {
  final DbHelper _dbHelper;

  PremiumRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  // --- Professionals ---

  Future<List<ProfessionalModel>> getProfessionals({String? specialty}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.professionals,
      where: specialty != null ? '${ProfessionalCols.specialty} = ?' : null,
      whereArgs: specialty != null ? [specialty] : null,
      orderBy: '${ProfessionalCols.rating} DESC',
    );
    return rows.map(ProfessionalModel.fromMap).toList();
  }

  Future<ProfessionalModel?> getProfessionalById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.professionals,
      where: '${ProfessionalCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProfessionalModel.fromMap(rows.first);
  }

  Future<int> insertProfessional(ProfessionalModel professional) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.professionals, professional.toMap());
  }

  Future<int> updateProfessional(ProfessionalModel professional) async {
    if (professional.id == null) {
      throw ArgumentError(
        'ProfessionalModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.professionals,
      professional.toMap(),
      where: '${ProfessionalCols.id} = ?',
      whereArgs: [professional.id],
    );
  }

  Future<int> deleteProfessional(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.professionals,
      where: '${ProfessionalCols.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Premium Requests ---

  Future<List<PremiumRequestModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.premiumRequests,
      orderBy: '${PremiumRequestCols.id} DESC',
    );
    return rows.map(PremiumRequestModel.fromMap).toList();
  }

  Future<PremiumRequestModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.premiumRequests,
      where: '${PremiumRequestCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PremiumRequestModel.fromMap(rows.first);
  }

  Future<List<PremiumRequestModel>> getRequestsByUser(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.premiumRequests,
      where: '${PremiumRequestCols.userId} = ?',
      whereArgs: [userId],
      orderBy: '${PremiumRequestCols.id} DESC',
    );
    return rows.map(PremiumRequestModel.fromMap).toList();
  }

  Future<int> insert(PremiumRequestModel request) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.premiumRequests, request.toMap());
  }

  Future<int> update(PremiumRequestModel request) async {
    if (request.id == null) {
      throw ArgumentError(
        'PremiumRequestModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.premiumRequests,
      request.toMap(),
      where: '${PremiumRequestCols.id} = ?',
      whereArgs: [request.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.premiumRequests,
      where: '${PremiumRequestCols.id} = ?',
      whereArgs: [id],
    );
  }
}
