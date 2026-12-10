import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/database/db_constants.dart';

class DbHelper {
  DbHelper._();

  static final DbHelper instance = DbHelper._();
  static const String _dbName = 'binamarket.db';
  static const int _dbVersion = 5;

  Database? _database;
  Duration? lastSeedDuration;
  static bool _factoryInitialized = false;

  static void _ensureFactory() {
    if (_factoryInitialized) return;
    _factoryInitialized = true;
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _ensureFactory();
    WidgetsFlutterBinding.ensureInitialized();
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    _database = await _openAtPath(dbPath);
    return _database!;
  }

  @visibleForTesting
  Future<Database> openInMemoryForTest() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = await _openAtPath(inMemoryDatabasePath);
    return _database!;
  }

  @visibleForTesting
  Future<void> closeForTest() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }

  @visibleForTesting
  Future<Database> openAtPathForTest(String path) async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = await _openAtPath(path);
    return _database!;
  }

  Future<Database> _openAtPath(String path) {
    _ensureFactory();
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. wilayas (server-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.wilayas} (
        ${WilayaCols.code} INTEGER PRIMARY KEY,
        ${WilayaCols.name} TEXT NOT NULL,
        ${WilayaCols.region} TEXT NOT NULL,
        ${WilayaCols.lat} REAL NOT NULL,
        ${WilayaCols.lng} REAL NOT NULL,
        ${WilayaCols.deliveryAvailable} INTEGER NOT NULL DEFAULT 1,
        ${WilayaCols.deliveryFee} REAL NOT NULL DEFAULT 0,
        ${WilayaCols.remoteId} TEXT UNIQUE
      )
    ''');

    // 2. communes (server-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.communes} (
        ${CommuneCols.id} INTEGER PRIMARY KEY,
        ${CommuneCols.wilayaCode} INTEGER NOT NULL,
        ${CommuneCols.name} TEXT NOT NULL,
        ${CommuneCols.arName} TEXT,
        ${CommuneCols.postCode} TEXT,
        ${CommuneCols.latitude} REAL,
        ${CommuneCols.longitude} REAL,
        FOREIGN KEY (${CommuneCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_communes_wilaya_code ON ${DbTables.communes}(${CommuneCols.wilayaCode})',
    );

    // 3. users (cached profile only, no password)
    await db.execute('''
      CREATE TABLE ${DbTables.users} (
        ${UserCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${UserCols.remoteId} TEXT,
        ${UserCols.name} TEXT NOT NULL,
        ${UserCols.email} TEXT,
        ${UserCols.phone} TEXT,
        ${UserCols.wilayaCode} INTEGER,
        ${UserCols.communeId} INTEGER,
        ${UserCols.address} TEXT,
        ${UserCols.profileImagePath} TEXT,
        ${UserCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${UserCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE SET NULL,
        FOREIGN KEY (${UserCols.communeId}) REFERENCES ${DbTables.communes}(${CommuneCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_users_wilaya_code ON ${DbTables.users}(${UserCols.wilayaCode})',
    );
    await db.execute(
      'CREATE INDEX idx_users_commune_id ON ${DbTables.users}(${UserCols.communeId})',
    );

    // 4. suppliers (server-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.suppliers} (
        ${SupplierCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${SupplierCols.remoteId} TEXT UNIQUE,
        ${SupplierCols.name} TEXT NOT NULL,
        ${SupplierCols.wilayaCode} INTEGER,
        ${SupplierCols.phone} TEXT,
        ${SupplierCols.rating} REAL,
        ${SupplierCols.isVerified} INTEGER NOT NULL DEFAULT 0,
        ${SupplierCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${SupplierCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_suppliers_wilaya_code ON ${DbTables.suppliers}(${SupplierCols.wilayaCode})',
    );

    // 5. professionals (server-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.professionals} (
        ${ProfessionalCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ProfessionalCols.remoteId} TEXT UNIQUE,
        ${ProfessionalCols.name} TEXT NOT NULL,
        ${ProfessionalCols.specialty} TEXT NOT NULL CHECK(${ProfessionalCols.specialty} IN ('architect', 'civil_engineer')),
        ${ProfessionalCols.wilayaCode} INTEGER,
        ${ProfessionalCols.bio} TEXT,
        ${ProfessionalCols.rating} REAL,
        ${ProfessionalCols.photoUrl} TEXT,
        ${ProfessionalCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${ProfessionalCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_professionals_wilaya_code ON ${DbTables.professionals}(${ProfessionalCols.wilayaCode})',
    );

    // 6. store_products (server-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.storeProducts} (
        ${StoreProductCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${StoreProductCols.remoteId} TEXT UNIQUE,
        ${StoreProductCols.name} TEXT NOT NULL,
        ${StoreProductCols.category} TEXT,
        ${StoreProductCols.unit} TEXT,
        ${StoreProductCols.price} REAL NOT NULL,
        ${StoreProductCols.stock} INTEGER,
        ${StoreProductCols.imageUrl} TEXT,
        ${StoreProductCols.specBadge} TEXT,
        ${StoreProductCols.normBadge} TEXT,
        ${StoreProductCols.updatedLabel} TEXT,
        ${StoreProductCols.deliveryLabel} TEXT,
        ${StoreProductCols.hasDelivery} INTEGER NOT NULL DEFAULT 1,
        ${StoreProductCols.supplierId} INTEGER,
        FOREIGN KEY (${StoreProductCols.supplierId}) REFERENCES ${DbTables.suppliers}(${SupplierCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_store_products_supplier_id ON ${DbTables.storeProducts}(${StoreProductCols.supplierId})',
    );

    // 7. projects (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.projects} (
        ${ProjectCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ProjectCols.remoteId} TEXT,
        ${ProjectCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${ProjectCols.userId} INTEGER NOT NULL,
        ${ProjectCols.name} TEXT NOT NULL,
        ${ProjectCols.buildingType} TEXT CHECK(${ProjectCols.buildingType} IN ('house', 'school', 'other')),
        ${ProjectCols.landAreaM2} REAL,
        ${ProjectCols.totalBudget} REAL,
        ${ProjectCols.wilayaCode} INTEGER,
        ${ProjectCols.status} TEXT NOT NULL DEFAULT 'active',
        ${ProjectCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${ProjectCols.userId}) REFERENCES ${DbTables.users}(${UserCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${ProjectCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_projects_user_id ON ${DbTables.projects}(${ProjectCols.userId})',
    );
    await db.execute(
      'CREATE INDEX idx_projects_wilaya_code ON ${DbTables.projects}(${ProjectCols.wilayaCode})',
    );

    // 8. project_phases (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.projectPhases} (
        ${ProjectPhaseCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ProjectPhaseCols.remoteId} TEXT,
        ${ProjectPhaseCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${ProjectPhaseCols.projectId} INTEGER NOT NULL,
        ${ProjectPhaseCols.name} TEXT NOT NULL,
        ${ProjectPhaseCols.orderIndex} INTEGER,
        ${ProjectPhaseCols.allocatedBudget} REAL,
        ${ProjectPhaseCols.status} TEXT NOT NULL DEFAULT 'not_started' CHECK(${ProjectPhaseCols.status} IN ('not_started', 'in_progress', 'done')),
        ${ProjectPhaseCols.progressPercent} INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (${ProjectPhaseCols.projectId}) REFERENCES ${DbTables.projects}(${ProjectCols.id}) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_project_phases_project_id ON ${DbTables.projectPhases}(${ProjectPhaseCols.projectId})',
    );

    // 9. project_expenses (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.projectExpenses} (
        ${ProjectExpenseCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ProjectExpenseCols.remoteId} TEXT,
        ${ProjectExpenseCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${ProjectExpenseCols.projectId} INTEGER NOT NULL,
        ${ProjectExpenseCols.phaseId} INTEGER,
        ${ProjectExpenseCols.amount} REAL NOT NULL,
        ${ProjectExpenseCols.description} TEXT,
        ${ProjectExpenseCols.expenseDate} TEXT NOT NULL,
        FOREIGN KEY (${ProjectExpenseCols.projectId}) REFERENCES ${DbTables.projects}(${ProjectCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${ProjectExpenseCols.phaseId}) REFERENCES ${DbTables.projectPhases}(${ProjectPhaseCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_project_expenses_project_id ON ${DbTables.projectExpenses}(${ProjectExpenseCols.projectId})',
    );
    await db.execute(
      'CREATE INDEX idx_project_expenses_phase_id ON ${DbTables.projectExpenses}(${ProjectExpenseCols.phaseId})',
    );

    // 10. calculator_estimates (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.calculatorEstimates} (
        ${CalculatorEstimateCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${CalculatorEstimateCols.remoteId} TEXT,
        ${CalculatorEstimateCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${CalculatorEstimateCols.projectId} INTEGER NOT NULL,
        ${CalculatorEstimateCols.title} TEXT,
        ${CalculatorEstimateCols.buildingType} TEXT CHECK(${CalculatorEstimateCols.buildingType} IN ('house', 'school', 'other')),
        ${CalculatorEstimateCols.areaM2} REAL,
        ${CalculatorEstimateCols.levelIndex} INTEGER NOT NULL DEFAULT 1,
        ${CalculatorEstimateCols.lossPercent} INTEGER NOT NULL DEFAULT 10,
        ${CalculatorEstimateCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${CalculatorEstimateCols.projectId}) REFERENCES ${DbTables.projects}(${ProjectCols.id}) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_calculator_estimates_project_id ON ${DbTables.calculatorEstimates}(${CalculatorEstimateCols.projectId})',
    );

    // 11. calculator_material_items (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.calculatorMaterialItems} (
        ${CalculatorMaterialItemCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${CalculatorMaterialItemCols.remoteId} TEXT,
        ${CalculatorMaterialItemCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${CalculatorMaterialItemCols.estimateId} INTEGER NOT NULL,
        ${CalculatorMaterialItemCols.materialName} TEXT NOT NULL,
        ${CalculatorMaterialItemCols.quantity} REAL,
        ${CalculatorMaterialItemCols.unit} TEXT,
        ${CalculatorMaterialItemCols.productId} INTEGER,
        FOREIGN KEY (${CalculatorMaterialItemCols.estimateId}) REFERENCES ${DbTables.calculatorEstimates}(${CalculatorEstimateCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${CalculatorMaterialItemCols.productId}) REFERENCES ${DbTables.storeProducts}(${StoreProductCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_calc_items_estimate_id ON ${DbTables.calculatorMaterialItems}(${CalculatorMaterialItemCols.estimateId})',
    );
    await db.execute(
      'CREATE INDEX idx_calc_items_product_id ON ${DbTables.calculatorMaterialItems}(${CalculatorMaterialItemCols.productId})',
    );

    // 12. orders (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.orders} (
        ${OrderCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${OrderCols.remoteId} TEXT,
        ${OrderCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${OrderCols.projectId} INTEGER NOT NULL,
        ${OrderCols.status} TEXT NOT NULL DEFAULT 'draft' CHECK(${OrderCols.status} IN ('draft', 'placed', 'delivered', 'cancelled')),
        ${OrderCols.wilayaCode} INTEGER,
        ${OrderCols.communeId} INTEGER,
        ${OrderCols.address} TEXT,
        ${OrderCols.deliveryMethod} TEXT NOT NULL DEFAULT 'direct' CHECK(${OrderCols.deliveryMethod} IN ('direct', 'pickup')),
        ${OrderCols.paymentMethod} TEXT CHECK(${OrderCols.paymentMethod} IS NULL OR ${OrderCols.paymentMethod} IN ('edahabia', 'cib', 'cash')),
        ${OrderCols.deliveryFee} REAL NOT NULL DEFAULT 0,
        ${OrderCols.total} REAL NOT NULL DEFAULT 0,
        ${OrderCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${OrderCols.projectId}) REFERENCES ${DbTables.projects}(${ProjectCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${OrderCols.wilayaCode}) REFERENCES ${DbTables.wilayas}(${WilayaCols.code}) ON DELETE SET NULL,
        FOREIGN KEY (${OrderCols.communeId}) REFERENCES ${DbTables.communes}(${CommuneCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_orders_project_id ON ${DbTables.orders}(${OrderCols.projectId})',
    );
    await db.execute(
      'CREATE INDEX idx_orders_wilaya_code ON ${DbTables.orders}(${OrderCols.wilayaCode})',
    );
    await db.execute(
      'CREATE INDEX idx_orders_commune_id ON ${DbTables.orders}(${OrderCols.communeId})',
    );
    await db.execute(
      "CREATE UNIQUE INDEX idx_orders_unique_draft_per_project ON ${DbTables.orders}(${OrderCols.projectId}) WHERE ${OrderCols.status} = 'draft'",
    );

    // 13. order_items (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.orderItems} (
        ${OrderItemCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${OrderItemCols.remoteId} TEXT,
        ${OrderItemCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${OrderItemCols.orderId} INTEGER NOT NULL,
        ${OrderItemCols.productId} INTEGER NOT NULL,
        ${OrderItemCols.quantity} INTEGER NOT NULL CHECK(${OrderItemCols.quantity} > 0),
        ${OrderItemCols.unitPrice} REAL NOT NULL,
        UNIQUE(${OrderItemCols.orderId}, ${OrderItemCols.productId}),
        FOREIGN KEY (${OrderItemCols.orderId}) REFERENCES ${DbTables.orders}(${OrderCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${OrderItemCols.productId}) REFERENCES ${DbTables.storeProducts}(${StoreProductCols.id}) ON DELETE RESTRICT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_order_items_order_id ON ${DbTables.orderItems}(${OrderItemCols.orderId})',
    );
    await db.execute(
      'CREATE INDEX idx_order_items_product_id ON ${DbTables.orderItems}(${OrderItemCols.productId})',
    );

    // 14. premium_requests (user-owned)
    await db.execute('''
      CREATE TABLE ${DbTables.premiumRequests} (
        ${PremiumRequestCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${PremiumRequestCols.remoteId} TEXT,
        ${PremiumRequestCols.synced} INTEGER NOT NULL DEFAULT 0,
        ${PremiumRequestCols.userId} INTEGER NOT NULL,
        ${PremiumRequestCols.projectId} INTEGER,
        ${PremiumRequestCols.professionalId} INTEGER,
        ${PremiumRequestCols.serviceType} TEXT CHECK(${PremiumRequestCols.serviceType} IN ('plan', 'design_3d', 'consultation', 'cost_estimate')),
        ${PremiumRequestCols.status} TEXT NOT NULL DEFAULT 'pending' CHECK(${PremiumRequestCols.status} IN ('pending', 'accepted', 'done')),
        ${PremiumRequestCols.message} TEXT,
        ${PremiumRequestCols.price} REAL,
        ${PremiumRequestCols.attachmentPath} TEXT,
        ${PremiumRequestCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${PremiumRequestCols.userId}) REFERENCES ${DbTables.users}(${UserCols.id}) ON DELETE CASCADE,
        FOREIGN KEY (${PremiumRequestCols.projectId}) REFERENCES ${DbTables.projects}(${ProjectCols.id}) ON DELETE SET NULL,
        FOREIGN KEY (${PremiumRequestCols.professionalId}) REFERENCES ${DbTables.professionals}(${ProfessionalCols.id}) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_premium_requests_user_id ON ${DbTables.premiumRequests}(${PremiumRequestCols.userId})',
    );
    await db.execute(
      'CREATE INDEX idx_premium_requests_project_id ON ${DbTables.premiumRequests}(${PremiumRequestCols.projectId})',
    );
    await db.execute(
      'CREATE INDEX idx_premium_requests_professional_id ON ${DbTables.premiumRequests}(${PremiumRequestCols.professionalId})',
    );

    // 15. notifications
    await db.execute('''
      CREATE TABLE ${DbTables.notifications} (
        ${NotificationCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${NotificationCols.userId} INTEGER NOT NULL,
        ${NotificationCols.title} TEXT NOT NULL,
        ${NotificationCols.body} TEXT,
        ${NotificationCols.type} TEXT,
        ${NotificationCols.isRead} INTEGER NOT NULL DEFAULT 0,
        ${NotificationCols.createdAt} TEXT NOT NULL,
        FOREIGN KEY (${NotificationCols.userId}) REFERENCES ${DbTables.users}(${UserCols.id}) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_notifications_user_id ON ${DbTables.notifications}(${NotificationCols.userId})',
    );

    await _seedLocations(db);
  }

  Future<void> _seedLocations(Database db) async {
    final sw = Stopwatch()..start();
    final rawJson = await rootBundle.loadString('assets/data/communes.json');
    final List<dynamic> communesList = json.decode(rawJson) as List<dynamic>;

    final batch = db.batch();

    for (final w in algeriaWilayas) {
      batch.insert(DbTables.wilayas, {
        WilayaCols.code: int.parse(w.code),
        WilayaCols.name: w.name,
        WilayaCols.region: w.region,
        WilayaCols.lat: w.lat,
        WilayaCols.lng: w.lng,
        WilayaCols.deliveryAvailable: 1,
        // TODO: real per-wilaya delivery fees will come from the backend
        WilayaCols.deliveryFee: 24000.0,
      });
    }

    for (final item in communesList) {
      final map = item as Map<String, dynamic>;
      batch.insert(DbTables.communes, {
        CommuneCols.id: int.parse(map['id'].toString()),
        CommuneCols.wilayaCode: int.parse(map['wilaya_id'].toString()),
        CommuneCols.name: map['name'].toString(),
        CommuneCols.arName: map['ar_name']?.toString(),
        CommuneCols.postCode: map['post_code']?.toString(),
        CommuneCols.latitude: double.tryParse(
          map['latitude']?.toString() ?? '',
        ),
        CommuneCols.longitude: double.tryParse(
          map['longitude']?.toString() ?? '',
        ),
      });
    }

    await batch.commit(noResult: true);
    sw.stop();
    lastSeedDuration = sw.elapsed;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE ${DbTables.calculatorEstimates} '
        'ADD COLUMN ${CalculatorEstimateCols.levelIndex} INTEGER NOT NULL DEFAULT 1',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.calculatorEstimates} '
        'ADD COLUMN ${CalculatorEstimateCols.lossPercent} INTEGER NOT NULL DEFAULT 10',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE ${DbTables.suppliers} '
        'ADD COLUMN ${SupplierCols.isVerified} INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.storeProducts} '
        'ADD COLUMN ${StoreProductCols.specBadge} TEXT',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.storeProducts} '
        'ADD COLUMN ${StoreProductCols.normBadge} TEXT',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.storeProducts} '
        'ADD COLUMN ${StoreProductCols.updatedLabel} TEXT',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.storeProducts} '
        'ADD COLUMN ${StoreProductCols.deliveryLabel} TEXT',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.storeProducts} '
        'ADD COLUMN ${StoreProductCols.hasDelivery} INTEGER NOT NULL DEFAULT 1',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.orders} '
        "ADD COLUMN ${OrderCols.deliveryMethod} TEXT NOT NULL DEFAULT 'direct' CHECK(${OrderCols.deliveryMethod} IN ('direct', 'pickup'))",
      );
      await db.execute(
        'ALTER TABLE ${DbTables.orders} '
        "ADD COLUMN ${OrderCols.paymentMethod} TEXT CHECK(${OrderCols.paymentMethod} IS NULL OR ${OrderCols.paymentMethod} IN ('edahabia', 'cib', 'cash'))",
      );
      // TODO: real per-wilaya delivery fees will come from the backend
      await db.execute(
        'UPDATE ${DbTables.wilayas} SET ${WilayaCols.deliveryFee} = 24000 WHERE ${WilayaCols.deliveryFee} = 0',
      );
    }
    if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.communeId} INTEGER REFERENCES ${DbTables.communes}(${CommuneCols.id}) ON DELETE SET NULL',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.address} TEXT',
      );
      await db.execute(
        'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.profileImagePath} TEXT',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_users_commune_id ON ${DbTables.users}(${UserCols.communeId})',
      );
    }
    if (oldVersion < 5) {
      await db.execute(
        'ALTER TABLE ${DbTables.notifications} ADD COLUMN ${NotificationCols.type} TEXT',
      );
      await db.update(
        DbTables.notifications,
        {NotificationCols.type: NotificationTypes.experts},
        where: '${NotificationCols.title} IN (?, ?)',
        whereArgs: ['DPA Report Annotated', 'Site Visit Scheduled'],
      );
      await db.update(
        DbTables.notifications,
        {NotificationCols.type: NotificationTypes.site},
        where: '${NotificationCols.title} = ?',
        whereArgs: ['Delivery Unloaded'],
      );
      await db.update(
        DbTables.notifications,
        {NotificationCols.type: NotificationTypes.quotesOrders},
        where: '${NotificationCols.title} IN (?, ?)',
        whereArgs: ['Quote Approved', 'Price Alert • Rebar Steel'],
      );
    }
  }
}
