import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/commune_model.dart';
import 'package:binamarket/core/locations/wilaya_model.dart';

class LocationsRepository {
  final DbHelper _dbHelper;

  LocationsRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  Future<List<WilayaModel>> getWilayas() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.wilayas,
      orderBy: '${WilayaCols.code} ASC',
    );
    return rows.map(WilayaModel.fromMap).toList();
  }

  Future<WilayaModel?> getWilayaByCode(int code) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.wilayas,
      where: '${WilayaCols.code} = ?',
      whereArgs: [code],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WilayaModel.fromMap(rows.first);
  }

  Future<List<CommuneModel>> getCommunesByWilaya(int wilayaCode) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.communes,
      where: '${CommuneCols.wilayaCode} = ?',
      whereArgs: [wilayaCode],
      orderBy: '${CommuneCols.name} ASC',
    );
    return rows.map(CommuneModel.fromMap).toList();
  }

  Future<List<CommuneModel>> searchCommunes(
    String query, {
    int? wilayaCode,
  }) async {
    final db = await _dbHelper.database;
    final pattern = '%${query.trim()}%';
    if (wilayaCode != null) {
      final rows = await db.query(
        DbTables.communes,
        where:
            '${CommuneCols.wilayaCode} = ? AND (${CommuneCols.name} LIKE ? OR ${CommuneCols.arName} LIKE ?)',
        whereArgs: [wilayaCode, pattern, pattern],
        orderBy: '${CommuneCols.name} ASC',
      );
      return rows.map(CommuneModel.fromMap).toList();
    }
    final rows = await db.query(
      DbTables.communes,
      where: '${CommuneCols.name} LIKE ? OR ${CommuneCols.arName} LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: '${CommuneCols.name} ASC',
      limit: 50,
    );
    return rows.map(CommuneModel.fromMap).toList();
  }

  Future<bool> isDeliveryAvailable(int wilayaCode) async {
    final wilaya = await getWilayaByCode(wilayaCode);
    return wilaya?.deliveryAvailable ?? false;
  }

  Future<int> updateWilayaDelivery({
    required int code,
    required bool deliveryAvailable,
    required double deliveryFee,
  }) async {
    final db = await _dbHelper.database;
    return db.update(
      DbTables.wilayas,
      {
        WilayaCols.deliveryAvailable: deliveryAvailable ? 1 : 0,
        WilayaCols.deliveryFee: deliveryFee,
      },
      where: '${WilayaCols.code} = ?',
      whereArgs: [code],
    );
  }

  Future<int> deleteWilaya(int code) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.wilayas,
      where: '${WilayaCols.code} = ?',
      whereArgs: [code],
    );
  }
}
