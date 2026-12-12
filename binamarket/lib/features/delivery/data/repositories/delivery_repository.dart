import 'package:flutter/foundation.dart' show debugPrint;

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/api_client.dart';
import 'package:binamarket/core/services/sentry_service.dart';
import 'package:binamarket/features/delivery/data/models/order_item_model.dart';
import 'package:binamarket/features/delivery/data/models/order_model.dart';

class CartLineItem {
  final OrderItemModel item;
  final String productName;
  final String unit;
  final String supplierName;
  final int? stock;

  const CartLineItem({
    required this.item,
    required this.productName,
    required this.unit,
    required this.supplierName,
    this.stock,
  });

  double get lineTotal => item.quantity * item.unitPrice;
}

class DeliveryRepository {
  final DbHelper _dbHelper;
  final LocationsRepository _locationsRepository;
  final ApiClient _apiClient;

  DeliveryRepository({
    DbHelper? dbHelper,
    LocationsRepository? locationsRepository,
    ApiClient? apiClient,
  })  : _dbHelper = dbHelper ?? DbHelper.instance,
        _locationsRepository =
            locationsRepository ?? LocationsRepository(dbHelper: dbHelper),
        _apiClient = apiClient ?? ApiClient();

  // --- Orders ---

  Future<List<OrderModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orders,
      orderBy: '${OrderCols.id} DESC',
    );
    return rows.map(OrderModel.fromMap).toList();
  }

  Future<OrderModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orders,
      where: '${OrderCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OrderModel.fromMap(rows.first);
  }

  Future<int> insert(OrderModel order) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.orders, order.toMap());
  }

  Future<int> update(OrderModel order) async {
    if (order.id == null) {
      throw ArgumentError('OrderModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.orders,
      order.toMap(),
      where: '${OrderCols.id} = ?',
      whereArgs: [order.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.orders,
      where: '${OrderCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<OrderModel> getOrCreateDraftOrder(int projectId) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final existing = await txn.query(
        DbTables.orders,
        where: "${OrderCols.projectId} = ? AND ${OrderCols.status} = 'draft'",
        whereArgs: [projectId],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        return OrderModel.fromMap(existing.first);
      }
      final draft = OrderModel(
        projectId: projectId,
        status: 'draft',
        createdAt: DateTime.now().toIso8601String(),
      );
      final id = await txn.insert(DbTables.orders, draft.toMap());
      return draft.copyWith(id: id);
    });
  }

  // --- Order Items ---

  Future<List<OrderItemModel>> getAllItems() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orderItems,
      orderBy: '${OrderItemCols.id} ASC',
    );
    return rows.map(OrderItemModel.fromMap).toList();
  }

  Future<OrderItemModel?> getItemById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orderItems,
      where: '${OrderItemCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OrderItemModel.fromMap(rows.first);
  }

  Future<List<OrderItemModel>> getItemsByOrder(int orderId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orderItems,
      where: '${OrderItemCols.orderId} = ?',
      whereArgs: [orderId],
      orderBy: '${OrderItemCols.id} ASC',
    );
    return rows.map(OrderItemModel.fromMap).toList();
  }

  Future<List<CartLineItem>> getCartLinesByOrder(int orderId) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT oi.*,
             sp.${StoreProductCols.name} AS product_name,
             COALESCE(sp.${StoreProductCols.unit}, 'unit') AS product_unit,
             sp.${StoreProductCols.stock} AS product_stock,
             COALESCE(s.${SupplierCols.name}, 'Supplier') AS supplier_name
      FROM ${DbTables.orderItems} oi
      INNER JOIN ${DbTables.storeProducts} sp
        ON sp.${StoreProductCols.id} = oi.${OrderItemCols.productId}
      LEFT JOIN ${DbTables.suppliers} s
        ON s.${SupplierCols.id} = sp.${StoreProductCols.supplierId}
      WHERE oi.${OrderItemCols.orderId} = ?
      ORDER BY oi.${OrderItemCols.id} ASC
      ''',
      [orderId],
    );
    return rows.map((row) {
      return CartLineItem(
        item: OrderItemModel.fromMap(row),
        productName: row['product_name'] as String,
        unit: row['product_unit'] as String,
        supplierName: row['supplier_name'] as String,
        stock: row['product_stock'] as int?,
      );
    }).toList();
  }

  Future<List<OrderModel>> getOrderHistory(int projectId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.orders,
      where: "${OrderCols.projectId} = ? AND ${OrderCols.status} != 'draft'",
      whereArgs: [projectId],
      orderBy: '${OrderCols.id} DESC',
    );
    return rows.map(OrderModel.fromMap).toList();
  }

  Future<int> addOrUpdateItem(
    int orderId,
    int productId,
    int quantity,
  ) async {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than 0');
    }
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final productRows = await txn.query(
        DbTables.storeProducts,
        columns: [StoreProductCols.price],
        where: '${StoreProductCols.id} = ?',
        whereArgs: [productId],
        limit: 1,
      );
      if (productRows.isEmpty) {
        throw StateError('Product $productId not found');
      }
      final unitPrice =
          (productRows.first[StoreProductCols.price] as num).toDouble();

      final existing = await txn.query(
        DbTables.orderItems,
        where:
            '${OrderItemCols.orderId} = ? AND ${OrderItemCols.productId} = ?',
        whereArgs: [orderId, productId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final existingId = existing.first[OrderItemCols.id] as int;
        await txn.update(
          DbTables.orderItems,
          {
            OrderItemCols.quantity: quantity,
            OrderItemCols.unitPrice: unitPrice,
          },
          where: '${OrderItemCols.id} = ?',
          whereArgs: [existingId],
        );
        return existingId;
      }

      return txn.insert(DbTables.orderItems, {
        OrderItemCols.orderId: orderId,
        OrderItemCols.productId: productId,
        OrderItemCols.quantity: quantity,
        OrderItemCols.unitPrice: unitPrice,
      });
    });
  }

  Future<int> removeItem(int itemId) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.orderItems,
      where: '${OrderItemCols.id} = ?',
      whereArgs: [itemId],
    );
  }

  Future<bool> isDeliveryAvailable(int wilayaCode) {
    return _locationsRepository.isDeliveryAvailable(wilayaCode);
  }

  Future<int> placeOrder(
    int orderId,
    int wilayaCode,
    String address,
    String deliveryMethod,
    String? paymentMethod, {
    int? communeId,
  }) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      double deliveryFee = 0.0;
      if (deliveryMethod == 'direct') {
        final wilayaRows = await txn.query(
          DbTables.wilayas,
          where: '${WilayaCols.code} = ?',
          whereArgs: [wilayaCode],
          limit: 1,
        );
        if (wilayaRows.isEmpty) {
          throw StateError('Wilaya $wilayaCode not found');
        }
        final available =
            (wilayaRows.first[WilayaCols.deliveryAvailable] as int) == 1;
        if (!available) {
          throw StateError('Delivery is not available for wilaya $wilayaCode');
        }
        deliveryFee =
            (wilayaRows.first[WilayaCols.deliveryFee] as num).toDouble();
      }

      final sumRows = await txn.rawQuery(
        'SELECT COALESCE(SUM(${OrderItemCols.quantity} * ${OrderItemCols.unitPrice}), 0) AS items_subtotal '
        'FROM ${DbTables.orderItems} '
        'WHERE ${OrderItemCols.orderId} = ?',
        [orderId],
      );
      final itemsSubtotal =
          (sumRows.first['items_subtotal'] as num? ?? 0).toDouble();
      final total = itemsSubtotal + deliveryFee;

      return txn.update(
        DbTables.orders,
        {
          OrderCols.status: 'placed',
          OrderCols.wilayaCode: wilayaCode,
          OrderCols.communeId: communeId,
          OrderCols.address: address,
          OrderCols.deliveryMethod: deliveryMethod,
          OrderCols.paymentMethod: paymentMethod,
          OrderCols.deliveryFee: deliveryFee,
          OrderCols.total: total,
        },
        where: '${OrderCols.id} = ?',
        whereArgs: [orderId],
      );
    });
  }

  /// Attempts to POST a placed order to `/orders` and mark it `synced = 1`.
  ///
  /// Never throws: on network failure or disabled API, leaves `synced = 0` so
  /// it can be retried on the next app start.
  Future<bool> syncOrderToBackend(int orderId) async {
    if (!_apiClient.isEnabled) return false;
    try {
      final db = await _dbHelper.database;
      final orderRows = await db.query(
        DbTables.orders,
        where: '${OrderCols.id} = ?',
        whereArgs: [orderId],
        limit: 1,
      );
      if (orderRows.isEmpty) return false;
      final order = OrderModel.fromMap(orderRows.first);
      if (order.status == 'draft') return false;

      final projRows = await db.query(
        DbTables.projects,
        columns: [ProjectCols.name],
        where: '${ProjectCols.id} = ?',
        whereArgs: [order.projectId],
        limit: 1,
      );
      final projectName = projRows.isNotEmpty
          ? (projRows.first[ProjectCols.name] as String? ?? 'Project')
          : 'Project';

      final itemRows = await db.rawQuery(
        'SELECT oi.${OrderItemCols.quantity}, oi.${OrderItemCols.unitPrice}, '
        'p.${StoreProductCols.remoteId} AS product_remote_id, '
        'oi.${OrderItemCols.productId} AS product_id '
        'FROM ${DbTables.orderItems} oi '
        'INNER JOIN ${DbTables.storeProducts} p ON p.${StoreProductCols.id} = oi.${OrderItemCols.productId} '
        'WHERE oi.${OrderItemCols.orderId} = ?',
        [orderId],
      );
      if (itemRows.isEmpty) return false;

      final items = itemRows.map((r) {
        final remoteId = r['product_remote_id'] as String?;
        final fallbackId = 'local-prod-${r['product_id']}';
        return {
          'product_remote_id':
              (remoteId != null && remoteId.isNotEmpty) ? remoteId : fallbackId,
          'quantity': r[OrderItemCols.quantity] as int,
          'unit_price': (r[OrderItemCols.unitPrice] as num).toDouble(),
        };
      }).toList();

      final payload = <String, dynamic>{
        'client_ref': 'local-$orderId',
        'project_name': projectName,
        'wilaya_code': order.wilayaCode ?? 35,
        'delivery_method': order.deliveryMethod,
        'delivery_fee': order.deliveryFee,
        'payment_method': order.paymentMethod,
        'address': order.address,
        'total': order.total,
        'items': items,
      };

      final res = await _apiClient.postJson('/orders', payload);
      final remoteId = res['remote_id'] as String?;
      if (remoteId != null && remoteId.isNotEmpty) {
        await db.update(
          DbTables.orders,
          {
            OrderCols.remoteId: remoteId,
            OrderCols.synced: 1,
          },
          where: '${OrderCols.id} = ?',
          whereArgs: [orderId],
        );
        return true;
      }
      return false;
    } catch (e, stackTrace) {
      debugPrint('DeliveryRepository.syncOrderToBackend($orderId) failed: $e');
      await SentryService.captureException(e, stackTrace: stackTrace);
      return false;
    }
  }

  /// Retries syncing all placed orders that still have `synced = 0`.
  Future<int> retryUnsyncedPlacedOrders() async {
    if (!_apiClient.isEnabled) return 0;
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        DbTables.orders,
        columns: [OrderCols.id],
        where: "${OrderCols.status} != 'draft' AND ${OrderCols.synced} = 0",
        orderBy: '${OrderCols.id} ASC',
      );
      var syncedCount = 0;
      for (final row in rows) {
        final id = row[OrderCols.id] as int?;
        if (id != null && await syncOrderToBackend(id)) {
          syncedCount++;
        }
      }
      return syncedCount;
    } catch (e, stackTrace) {
      debugPrint('DeliveryRepository.retryUnsyncedPlacedOrders failed: $e');
      await SentryService.captureException(e, stackTrace: stackTrace);
      return 0;
    }
  }
}
