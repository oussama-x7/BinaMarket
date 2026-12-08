import 'package:sqflite/sqflite.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';

class PremiumRepository {
  static const Map<String, String> serviceNameToDbType = {
    'Architectural Plans': 'plan',
    '3D Design': 'design_3d',
    'Professional Consultation': 'consultation',
    'Detailed Cost Estimation': 'cost_estimate',
  };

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

  /// Idempotently seeds the 3 existing professionals once if the table is empty.
  // TODO: replace local professionals seed with backend API sync
  Future<void> seedProfessionalsIfEmpty() async {
    final db = await _dbHelper.database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.professionals}'),
        ) ??
        0;
    if (count > 0) return;

    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    batch.insert(DbTables.professionals, {
      ProfessionalCols.remoteId: 'prof-1',
      ProfessionalCols.name: 'Amine Kaci',
      ProfessionalCols.specialty: 'architect',
      ProfessionalCols.wilayaCode: 16,
      ProfessionalCols.bio:
          'Board-Certified DPA Architect • Permit plans · Site supervision · 3D modeling',
      ProfessionalCols.rating: 4.9,
      ProfessionalCols.createdAt: now,
    });
    batch.insert(DbTables.professionals, {
      ProfessionalCols.remoteId: 'prof-2',
      ProfessionalCols.name: 'Yacine Benali',
      ProfessionalCols.specialty: 'civil_engineer',
      ProfessionalCols.wilayaCode: 35,
      ProfessionalCols.bio:
          'Civil Engineering Specialist (CTC) • Structural calc · Rebar · Foundation inspection',
      ProfessionalCols.rating: 5.0,
      ProfessionalCols.createdAt: now,
    });
    batch.insert(DbTables.professionals, {
      ProfessionalCols.remoteId: 'prof-3',
      ProfessionalCols.name: 'Samia Mansouri',
      ProfessionalCols.specialty: 'civil_engineer',
      ProfessionalCols.wilayaCode: 16,
      ProfessionalCols.bio:
          'Construction Quantity Surveyor • Budget audit · Price schedules · Quantity optimization',
      ProfessionalCols.rating: 4.8,
      ProfessionalCols.createdAt: now,
    });
    await batch.commit(noResult: true);
  }
}
