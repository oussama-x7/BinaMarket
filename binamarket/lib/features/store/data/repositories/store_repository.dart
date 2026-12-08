import 'package:sqflite/sqflite.dart';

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

  /// Idempotently seeds the 4 initial suppliers and 4 products from the
  /// existing hardcoded catalogue if both tables are empty.
  // TODO: replace local catalogue seed with backend API sync
  Future<void> seedCatalogueIfEmpty() async {
    final db = await _dbHelper.database;
    final supCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.suppliers}'),
        ) ??
        0;
    final prodCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.storeProducts}'),
        ) ??
        0;
    if (supCount > 0 || prodCount > 0) return;

    final now = DateTime.now().toIso8601String();
    final batch = db.batch();

    batch.insert(DbTables.suppliers, {
      SupplierCols.id: 1,
      SupplierCols.remoteId: 'sup-1',
      SupplierCols.name: 'Matériaux Mitidja & Fils',
      SupplierCols.wilayaCode: 9,
      SupplierCols.isVerified: 1,
      SupplierCols.createdAt: now,
    });
    batch.insert(DbTables.suppliers, {
      SupplierCols.id: 2,
      SupplierCols.remoteId: 'sup-2',
      SupplierCols.name: 'Briqueterie Centrale Boumerdès',
      SupplierCols.wilayaCode: 35,
      SupplierCols.isVerified: 1,
      SupplierCols.createdAt: now,
    });
    batch.insert(DbTables.suppliers, {
      SupplierCols.id: 3,
      SupplierCols.remoteId: 'sup-3',
      SupplierCols.name: 'Comptoir Métallurgique El-Harrach',
      SupplierCols.wilayaCode: 16,
      SupplierCols.isVerified: 1,
      SupplierCols.createdAt: now,
    });
    batch.insert(DbTables.suppliers, {
      SupplierCols.id: 4,
      SupplierCols.remoteId: 'sup-4',
      SupplierCols.name: 'Carrières du Sahel',
      SupplierCols.wilayaCode: 42,
      SupplierCols.isVerified: 1,
      SupplierCols.createdAt: now,
    });

    batch.insert(DbTables.storeProducts, {
      StoreProductCols.remoteId: 'p1',
      StoreProductCols.name: 'CPJ 42.5 Cement – Chlef',
      StoreProductCols.category: 'cement',
      StoreProductCols.unit: 'bag',
      StoreProductCols.price: 1250.0,
      StoreProductCols.stock: 1400,
      StoreProductCols.specBadge: '50 kg',
      StoreProductCols.normBadge: 'NA Norm',
      StoreProductCols.updatedLabel: 'Updated 2 days ago',
      StoreProductCols.deliveryLabel: 'Delivery available',
      StoreProductCols.hasDelivery: 1,
      StoreProductCols.supplierId: 1,
    });
    batch.insert(DbTables.storeProducts, {
      StoreProductCols.remoteId: 'p2',
      StoreProductCols.name: 'Red Clay Bricks (8 holes)',
      StoreProductCols.category: 'bricks',
      StoreProductCols.unit: 'pc',
      StoreProductCols.price: 48.0,
      StoreProductCols.stock: 8000,
      StoreProductCols.specBadge: '20x10x6.5',
      StoreProductCols.normBadge: 'Boumerdès',
      StoreProductCols.updatedLabel: 'Updated yesterday',
      StoreProductCols.deliveryLabel: 'Delivery available',
      StoreProductCols.hasDelivery: 1,
      StoreProductCols.supplierId: 2,
    });
    batch.insert(DbTables.storeProducts, {
      StoreProductCols.remoteId: 'p3',
      StoreProductCols.name: 'FeE500 HA Steel Rebar (12m)',
      StoreProductCols.category: 'steel',
      StoreProductCols.unit: 'tonne',
      StoreProductCols.price: 108000.0,
      StoreProductCols.stock: 24,
      StoreProductCols.specBadge: 'Ø12mm',
      StoreProductCols.normBadge: 'TOSYALI',
      StoreProductCols.updatedLabel: 'Updated today',
      StoreProductCols.deliveryLabel: 'Delivery available',
      StoreProductCols.hasDelivery: 1,
      StoreProductCols.supplierId: 3,
    });
    batch.insert(DbTables.storeProducts, {
      StoreProductCols.remoteId: 'p4',
      StoreProductCols.name: 'Washed River Sand 0/4',
      StoreProductCols.category: 'cement',
      StoreProductCols.unit: 'm³',
      StoreProductCols.price: 2800.0,
      StoreProductCols.stock: 0,
      StoreProductCols.specBadge: '0/4 washed',
      StoreProductCols.normBadge: 'Quarry',
      StoreProductCols.updatedLabel: 'Updated 3 days ago',
      StoreProductCols.deliveryLabel: 'Site pickup only',
      StoreProductCols.hasDelivery: 0,
      StoreProductCols.supplierId: 4,
    });

    await batch.commit(noResult: true);
  }
}
