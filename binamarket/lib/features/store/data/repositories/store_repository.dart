import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/services/api_client.dart';
import 'package:binamarket/core/services/sentry_service.dart';
import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/data/models/supplier_model.dart';

enum CatalogueSyncStatus { disabled, unchanged, updated, failed }

class CatalogueSyncResult {
  final CatalogueSyncStatus status;
  final int? version;

  const CatalogueSyncResult(this.status, {this.version});

  bool get updated => status == CatalogueSyncStatus.updated;
}

class StoreRepository {
  static const String catalogueVersionPrefKey = 'catalogue_sync_version';

  final DbHelper _dbHelper;
  final ApiClient _apiClient;

  StoreRepository({DbHelper? dbHelper, ApiClient? apiClient})
      : _dbHelper = dbHelper ?? DbHelper.instance,
        _apiClient = apiClient ?? ApiClient();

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

  /// Syncs suppliers and products from `GET /catalogue` into local SQLite.
  ///
  /// Matches by `remote_id` first, then by `name` (suppliers) or
  /// `name + supplier_id` (products), updating in place and inserting new rows
  /// without ever deleting existing rows so `order_items` and calculator FKs
  /// stay intact. Never throws; returns [CatalogueSyncResult.failed] offline.
  Future<CatalogueSyncResult> syncCatalogueFromBackend({
    bool force = false,
  }) async {
    if (!_apiClient.isEnabled) {
      if (kDebugMode) {
        debugPrint('StoreRepository.sync skipped: API_BASE_URL is empty');
      }
      return const CatalogueSyncResult(CatalogueSyncStatus.disabled);
    }
    if (kDebugMode) {
      debugPrint('StoreRepository.sync started (force=$force)');
    }
    try {
      final data = await _apiClient.getJson('/catalogue');
      final serverVersion = data['version'] as int?;
      final prefs = await SharedPreferences.getInstance();
      final lastVersion = prefs.getInt(catalogueVersionPrefKey);
      if (kDebugMode) {
        debugPrint(
          'StoreRepository.sync version: server=$serverVersion, stored=$lastVersion',
        );
      }
      if (!force && serverVersion != null && lastVersion == serverVersion) {
        if (kDebugMode) {
          debugPrint(
            'StoreRepository.sync skipped: version $serverVersion unchanged',
          );
        }
        return CatalogueSyncResult(
          CatalogueSyncStatus.unchanged,
          version: serverVersion,
        );
      }

      final suppliersRaw = (data['suppliers'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final productsRaw = (data['products'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();

      final db = await _dbHelper.database;
      final now = DateTime.now().toIso8601String();
      var insertedCount = 0;
      var updatedCount = 0;

      await db.transaction((txn) async {
        final supplierRemoteToLocal = <String, int>{};

        for (final s in suppliersRaw) {
          final remoteId = s['remote_id'] as String?;
          final name = s['name'] as String?;
          if (remoteId == null || name == null) continue;

          var existing = await txn.query(
            DbTables.suppliers,
            columns: [SupplierCols.id],
            where: '${SupplierCols.remoteId} = ?',
            whereArgs: [remoteId],
            limit: 1,
          );
          if (existing.isEmpty) {
            existing = await txn.query(
              DbTables.suppliers,
              columns: [SupplierCols.id],
              where: '${SupplierCols.name} = ?',
              whereArgs: [name],
              limit: 1,
            );
          }

          final values = <String, Object?>{
            SupplierCols.remoteId: remoteId,
            SupplierCols.name: name,
            SupplierCols.wilayaCode: s['wilaya_code'] as int?,
            SupplierCols.phone: s['phone'] as String?,
            SupplierCols.rating: (s['rating'] as num?)?.toDouble(),
            SupplierCols.isVerified: (s['is_verified'] as int?) ?? 0,
          };

          if (existing.isNotEmpty) {
            final localId = existing.first[SupplierCols.id] as int;
            await txn.update(
              DbTables.suppliers,
              values,
              where: '${SupplierCols.id} = ?',
              whereArgs: [localId],
            );
            supplierRemoteToLocal[remoteId] = localId;
          } else {
            values[SupplierCols.createdAt] = now;
            final localId = await txn.insert(DbTables.suppliers, values);
            supplierRemoteToLocal[remoteId] = localId;
          }
        }

        for (final p in productsRaw) {
          final remoteId = p['remote_id'] as String?;
          final name = p['name'] as String?;
          final category = p['category'] as String?;
          final unit = p['unit'] as String?;
          final price = (p['price'] as num?)?.toDouble();
          if (remoteId == null ||
              name == null ||
              category == null ||
              unit == null ||
              price == null) {
            continue;
          }

          final supplierRemoteId = p['supplier_remote_id'] as String?;
          final localSupplierId = supplierRemoteId != null
              ? supplierRemoteToLocal[supplierRemoteId]
              : null;

          var existing = await txn.query(
            DbTables.storeProducts,
            columns: [StoreProductCols.id, StoreProductCols.price],
            where: '${StoreProductCols.remoteId} = ?',
            whereArgs: [remoteId],
            limit: 1,
          );
          var matchType = 'remote_id';
          if (existing.isEmpty && localSupplierId != null) {
            existing = await txn.query(
              DbTables.storeProducts,
              columns: [StoreProductCols.id, StoreProductCols.price],
              where:
                  '${StoreProductCols.name} = ? AND ${StoreProductCols.supplierId} = ?',
              whereArgs: [name, localSupplierId],
              limit: 1,
            );
            matchType = existing.isNotEmpty ? 'name+supplier' : 'not found';
          } else if (existing.isEmpty) {
            matchType = 'not found';
          }

          final values = <String, Object?>{
            StoreProductCols.remoteId: remoteId,
            StoreProductCols.name: name,
            StoreProductCols.category: category,
            StoreProductCols.unit: unit,
            StoreProductCols.price: price,
            StoreProductCols.stock: p['stock'] as int?,
            StoreProductCols.imageUrl: p['image_url'] as String?,
            StoreProductCols.specBadge: p['spec_badge'] as String?,
            StoreProductCols.normBadge: p['norm_badge'] as String?,
            StoreProductCols.updatedLabel: p['updated_label'] as String?,
            StoreProductCols.deliveryLabel: p['delivery_label'] as String?,
            StoreProductCols.hasDelivery: (p['has_delivery'] as int?) ?? 1,
            StoreProductCols.supplierId: localSupplierId,
          };

          if (existing.isNotEmpty) {
            final localId = existing.first[StoreProductCols.id] as int;
            final oldPrice = (existing.first[StoreProductCols.price] as num?)?.toDouble();
            if (kDebugMode) {
              debugPrint(
                'StoreRepository.sync product remote_id=$remoteId matched by $matchType (id=$localId): price $oldPrice -> $price',
              );
            }
            await txn.update(
              DbTables.storeProducts,
              values,
              where: '${StoreProductCols.id} = ?',
              whereArgs: [localId],
            );
            updatedCount++;
          } else {
            if (kDebugMode) {
              debugPrint(
                'StoreRepository.sync product remote_id=$remoteId ($matchType): inserting price=$price',
              );
            }
            await txn.insert(DbTables.storeProducts, values);
            insertedCount++;
          }
        }
      });

      if (serverVersion != null) {
        await prefs.setInt(catalogueVersionPrefKey, serverVersion);
      }

      if (kDebugMode) {
        debugPrint(
          'StoreRepository.sync completed: inserted=$insertedCount, updated=$updatedCount',
        );
      }

      return CatalogueSyncResult(
        CatalogueSyncStatus.updated,
        version: serverVersion,
      );
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('StoreRepository.syncCatalogueFromBackend failed: $e');
      }
      await SentryService.captureException(e, stackTrace: stackTrace);
      return const CatalogueSyncResult(CatalogueSyncStatus.failed);
    }
  }
}
