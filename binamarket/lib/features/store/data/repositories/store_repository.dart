import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/data/models/supplier_model.dart';

class StoreRepository {
  final DbHelper _dbHelper;

  StoreRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  // --- Store Products ---

  Future<List<StoreProductModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.storeProducts,
      orderBy: '${StoreProductCols.name} ASC',
    );
    return rows.map(StoreProductModel.fromMap).toList();
  }

  Future<StoreProductModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.storeProducts,
      where: '${StoreProductCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StoreProductModel.fromMap(rows.first);
  }

  Future<int> insert(StoreProductModel product) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.storeProducts, product.toMap());
  }

  Future<int> update(StoreProductModel product) async {
    if (product.id == null) {
      throw ArgumentError(
        'StoreProductModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.storeProducts,
      product.toMap(),
      where: '${StoreProductCols.id} = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.storeProducts,
      where: '${StoreProductCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<List<StoreProductModel>> getByCategory(String category) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.storeProducts,
      where: '${StoreProductCols.category} = ?',
      whereArgs: [category],
      orderBy: '${StoreProductCols.price} ASC',
    );
    return rows.map(StoreProductModel.fromMap).toList();
  }

  Future<List<StoreProductModel>> compareByName(String name) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.storeProducts,
      where: '${StoreProductCols.name} = ?',
      whereArgs: [name],
      orderBy: '${StoreProductCols.price} ASC',
    );
    return rows.map(StoreProductModel.fromMap).toList();
  }

  // --- Suppliers ---

  Future<List<SupplierModel>> getSuppliers() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.suppliers,
      orderBy: '${SupplierCols.name} ASC',
    );
    return rows.map(SupplierModel.fromMap).toList();
  }

  Future<SupplierModel?> getSupplierById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.suppliers,
      where: '${SupplierCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return SupplierModel.fromMap(rows.first);
  }

  Future<int> insertSupplier(SupplierModel supplier) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.suppliers, supplier.toMap());
  }

  Future<int> updateSupplier(SupplierModel supplier) async {
    if (supplier.id == null) {
      throw ArgumentError('SupplierModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.suppliers,
      supplier.toMap(),
      where: '${SupplierCols.id} = ?',
      whereArgs: [supplier.id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.suppliers,
      where: '${SupplierCols.id} = ?',
      whereArgs: [id],
    );
  }
}
