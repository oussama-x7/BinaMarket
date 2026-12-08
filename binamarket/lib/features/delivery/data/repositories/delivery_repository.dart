import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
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

  DeliveryRepository({
    DbHelper? dbHelper,
    LocationsRepository? locationsRepository,
  })  : _dbHelper = dbHelper ?? DbHelper.instance,
        _locationsRepository =
            locationsRepository ?? LocationsRepository(dbHelper: dbHelper);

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
}
