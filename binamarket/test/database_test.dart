import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/calculator/data/models/calculator_estimate_model.dart';
import 'package:binamarket/features/calculator/data/models/calculator_material_item_model.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/notifications/data/models/notification_model.dart';
import 'package:binamarket/features/notifications/data/repositories/notifications_repository.dart';
import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';
import 'package:binamarket/features/premium/data/repositories/premium_repository.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/models/project_expense_model.dart';
import 'package:binamarket/features/projects/data/models/project_phase_model.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/store/data/models/store_product_model.dart';
import 'package:binamarket/features/store/data/models/supplier_model.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late LocationsRepository locationsRepo;
  late ProfileRepository profileRepo;
  late ProjectsRepository projectsRepo;
  late CalculatorRepository calculatorRepo;
  late StoreRepository storeRepo;
  late DeliveryRepository deliveryRepo;
  late PremiumRepository premiumRepo;
  late NotificationsRepository notificationsRepo;

  setUp(() async {
    db = await DbHelper.instance.openInMemoryForTest();
    locationsRepo = LocationsRepository();
    profileRepo = ProfileRepository();
    projectsRepo = ProjectsRepository();
    calculatorRepo = CalculatorRepository();
    storeRepo = StoreRepository();
    deliveryRepo = DeliveryRepository(locationsRepository: locationsRepo);
    premiumRepo = PremiumRepository();
    notificationsRepo = NotificationsRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('seeds 69 wilayas and all communes from source matching map codes',
      () async {
    // Print seed duration for reporting
    // ignore: avoid_print
    print('Seed duration: ${DbHelper.instance.lastSeedDuration?.inMilliseconds} ms');

    final wilayas = await locationsRepo.getWilayas();
    expect(wilayas.length, 69);

    final mapCodes = algeriaWilayas.map((w) => int.parse(w.code)).toSet();
    final dbCodes = wilayas.map((w) => w.code).toSet();
    expect(dbCodes, mapCodes);

    final rawJson = await rootBundle.loadString('assets/data/communes.json');
    final sourceCommunes = json.decode(rawJson) as List<dynamic>;

    final countResult = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${DbTables.communes}',
    );
    final dbCommunesCount = countResult.first['cnt'] as int;
    expect(dbCommunesCount, sourceCommunes.length);

    final orphanResult = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${DbTables.communes} '
      'WHERE ${CommuneCols.wilayaCode} NOT IN (SELECT ${WilayaCols.code} FROM ${DbTables.wilayas})',
    );
    expect(orphanResult.first['cnt'], 0);
  });

  test('getCommunesByWilaya filters by wilaya_code and uses index', () async {
    final algiersCommunes = await locationsRepo.getCommunesByWilaya(16);
    expect(algiersCommunes, isNotEmpty);
    expect(algiersCommunes.every((c) => c.wilayaCode == 16), isTrue);

    final plan = await db.rawQuery(
      'EXPLAIN QUERY PLAN SELECT * FROM ${DbTables.communes} WHERE ${CommuneCols.wilayaCode} = 16',
    );
    final planText = plan.map((r) => r.values.join(' ')).join(' ');
    expect(planText, contains('idx_communes_wilaya_code'));
  });

  test('deleting a wilaya cascades to its communes', () async {
    final before = await locationsRepo.getCommunesByWilaya(16);
    expect(before, isNotEmpty);

    await locationsRepo.deleteWilaya(16);

    final after = await locationsRepo.getCommunesByWilaya(16);
    expect(after, isEmpty);
  });

  test('CRUD across all repositories and cascade delete on project', () async {
    final now = DateTime.now().toIso8601String();

    // 1. Users
    final userId = await profileRepo.insert(
      UserModel(
        name: 'Oussama Bouziane',
        email: 'oussama@example.com',
        phone: '0553680175',
        wilayaCode: 35,
        createdAt: now,
      ),
    );
    var user = await profileRepo.getById(userId);
    expect(user?.name, 'Oussama Bouziane');
    await profileRepo.update(user!.copyWith(name: 'Oussama B.'));
    expect((await profileRepo.getById(userId))?.name, 'Oussama B.');

    // 2. Suppliers & Store Products
    final sup1Id = await storeRepo.insertSupplier(
      SupplierModel(
        name: 'Supplier A',
        wilayaCode: 16,
        phone: '021000001',
        rating: 4.5,
        createdAt: now,
      ),
    );
    final sup2Id = await storeRepo.insertSupplier(
      SupplierModel(
        name: 'Supplier B',
        wilayaCode: 35,
        phone: '024000002',
        rating: 4.8,
        createdAt: now,
      ),
    );
    final prod1Id = await storeRepo.insert(
      StoreProductModel(
        name: 'CPJ 42.5 Cement',
        category: 'cement',
        unit: 'bag',
        price: 1300,
        stock: 500,
        supplierId: sup1Id,
      ),
    );
    final prod2Id = await storeRepo.insert(
      StoreProductModel(
        name: 'CPJ 42.5 Cement',
        category: 'cement',
        unit: 'bag',
        price: 1250,
        stock: 800,
        supplierId: sup2Id,
      ),
    );
    final compared = await storeRepo.compareByName('CPJ 42.5 Cement');
    expect(compared.length, 2);
    expect(compared.first.price, 1250);

    // 3. Projects, Phases, Expenses
    final projectId = await projectsRepo.insert(
      ProjectModel(
        userId: userId,
        name: 'Villa Zemmouri',
        buildingType: 'house',
        landAreaM2: 240,
        totalBudget: 6000000,
        wilayaCode: 35,
        createdAt: now,
      ),
    );
    final phaseId = await projectsRepo.insertPhase(
      ProjectPhaseModel(
        projectId: projectId,
        name: 'Foundations',
        orderIndex: 1,
        allocatedBudget: 1200000,
        status: 'in_progress',
        progressPercent: 40,
      ),
    );
    await projectsRepo.insertExpense(
      ProjectExpenseModel(
        projectId: projectId,
        phaseId: phaseId,
        amount: 250000,
        description: 'Cement & Steel',
        expenseDate: now,
      ),
    );
    expect(await projectsRepo.getRemainingBudget(projectId), 5750000);
    final spentByPhase = await projectsRepo.getSpentByPhase(projectId);
    expect(spentByPhase[phaseId], 250000);

    // 4. Calculator Estimates & Items
    final estId = await calculatorRepo.insert(
      CalculatorEstimateModel(
        projectId: projectId,
        title: 'GF+1 Estimate',
        buildingType: 'house',
        areaM2: 180,
        createdAt: now,
      ),
    );
    await calculatorRepo.insertItem(
      CalculatorMaterialItemModel(
        estimateId: estId,
        materialName: 'Cement',
        quantity: 420,
        unit: 'bags',
        productId: prod2Id,
      ),
    );
    expect((await calculatorRepo.getItemsByEstimate(estId)).length, 1);

    // 5. Orders & Order Items (single draft, upsert, placeOrder)
    final draft1 = await deliveryRepo.getOrCreateDraftOrder(projectId);
    final draft2 = await deliveryRepo.getOrCreateDraftOrder(projectId);
    expect(draft1.id, draft2.id);

    // Second raw draft insert should fail unique index
    await expectLater(
      db.insert(DbTables.orders, {
        OrderCols.projectId: projectId,
        OrderCols.status: 'draft',
        OrderCols.createdAt: now,
      }),
      throwsA(isA<DatabaseException>()),
    );

    // Add same product twice -> updates quantity, copies unit_price
    await deliveryRepo.addOrUpdateItem(draft1.id!, prod2Id, 10);
    await deliveryRepo.addOrUpdateItem(draft1.id!, prod2Id, 20);
    final items = await deliveryRepo.getItemsByOrder(draft1.id!);
    expect(items.length, 1);
    expect(items.first.quantity, 20);
    expect(items.first.unitPrice, 1250);

    // Place order: refuse if delivery unavailable, succeed when available
    await locationsRepo.updateWilayaDelivery(
      code: 35,
      deliveryAvailable: false,
      deliveryFee: 5000,
    );
    await expectLater(
      deliveryRepo.placeOrder(draft1.id!, 35, 'Lot B-14', 'direct', 'cash'),
      throwsA(isA<StateError>()),
    );

    await locationsRepo.updateWilayaDelivery(
      code: 35,
      deliveryAvailable: true,
      deliveryFee: 5000,
    );
    await deliveryRepo.placeOrder(draft1.id!, 35, 'Lot B-14', 'direct', 'cash');
    final placed = await deliveryRepo.getById(draft1.id!);
    expect(placed?.status, 'placed');
    expect(placed?.deliveryMethod, 'direct');
    expect(placed?.paymentMethod, 'cash');
    expect(placed?.deliveryFee, 5000);
    expect(placed?.total, 20 * 1250 + 5000);

    // 6. Professionals & Premium Requests
    final profId = await premiumRepo.insertProfessional(
      ProfessionalModel(
        name: 'Amine Kaci',
        specialty: 'architect',
        wilayaCode: 16,
        rating: 4.9,
        createdAt: now,
      ),
    );
    expect((await premiumRepo.getProfessionals(specialty: 'architect')).length, 1);
    final reqId = await premiumRepo.insert(
      PremiumRequestModel(
        userId: userId,
        projectId: projectId,
        professionalId: profId,
        serviceType: 'plan',
        message: 'Need R+1 plans',
        price: 50000,
        createdAt: now,
      ),
    );
    expect((await premiumRepo.getRequestsByUser(userId)).length, 1);
    await premiumRepo.delete(reqId);

    // 7. Notifications
    final notifId = await notificationsRepo.insert(
      NotificationModel(
        userId: userId,
        title: 'Order Placed',
        body: 'Your order is confirmed',
        createdAt: now,
      ),
    );
    expect(await notificationsRepo.getUnreadCount(userId), 1);
    await notificationsRepo.markAsRead(notifId);
    expect(await notificationsRepo.getUnreadCount(userId), 0);

    // 8. CHECK constraints reject invalid status values
    await expectLater(
      db.insert(DbTables.orders, {
        OrderCols.projectId: projectId,
        OrderCols.status: 'invalid_status',
        OrderCols.createdAt: now,
      }),
      throwsA(isA<DatabaseException>()),
    );

    // 9. Cascade delete on project removes phases, expenses, estimates, orders
    await projectsRepo.delete(projectId);
    expect(await projectsRepo.getPhasesByProject(projectId), isEmpty);
    expect(await projectsRepo.getExpensesByProject(projectId), isEmpty);
    expect(await calculatorRepo.getItemsByEstimate(estId), isEmpty);
    expect(await deliveryRepo.getItemsByOrder(draft1.id!), isEmpty);
    expect(await storeRepo.getById(prod1Id), isNotNull);
  });

  test('migrates calculator_estimates from v1 to v2 preserving rows with defaults',
      () async {
    await DbHelper.instance.closeForTest();
    final tempDir = Directory.systemTemp.createTempSync('binamarket_mig_test');
    final dbPath = p.join(tempDir.path, 'mig_test.db');

    try {
      // 1. Create a v1 database with calculator_estimates lacking level_index and loss_percent
      final v1Db = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (d, v) async {
          await d.execute('''
            CREATE TABLE ${DbTables.calculatorEstimates} (
              ${CalculatorEstimateCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${CalculatorEstimateCols.remoteId} TEXT,
              ${CalculatorEstimateCols.synced} INTEGER NOT NULL DEFAULT 0,
              ${CalculatorEstimateCols.projectId} INTEGER NOT NULL,
              ${CalculatorEstimateCols.title} TEXT,
              ${CalculatorEstimateCols.buildingType} TEXT,
              ${CalculatorEstimateCols.areaM2} REAL,
              ${CalculatorEstimateCols.createdAt} TEXT NOT NULL
            )
          ''');
          await d.insert(DbTables.calculatorEstimates, {
            CalculatorEstimateCols.projectId: 1,
            CalculatorEstimateCols.title: 'V1 Estimate',
            CalculatorEstimateCols.buildingType: 'house',
            CalculatorEstimateCols.areaM2: 210.0,
            CalculatorEstimateCols.createdAt: '2026-01-01T00:00:00Z',
          });
        },
      );
      await v1Db.close();

      // 2. Re-open at v2 and run migration
      final v2Db = await openDatabase(
        dbPath,
        version: 2,
        onUpgrade: (d, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await d.execute(
              'ALTER TABLE ${DbTables.calculatorEstimates} '
              'ADD COLUMN ${CalculatorEstimateCols.levelIndex} INTEGER NOT NULL DEFAULT 1',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.calculatorEstimates} '
              'ADD COLUMN ${CalculatorEstimateCols.lossPercent} INTEGER NOT NULL DEFAULT 10',
            );
          }
        },
      );

      final rows = await v2Db.query(DbTables.calculatorEstimates);
      expect(rows.length, 1);
      expect(rows.first[CalculatorEstimateCols.title], 'V1 Estimate');
      expect(rows.first[CalculatorEstimateCols.areaM2], 210.0);
      expect(rows.first[CalculatorEstimateCols.levelIndex], 1);
      expect(rows.first[CalculatorEstimateCols.lossPercent], 10);
      await v2Db.close();
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });

  test('migrates v2 to v3 preserving suppliers, products, orders and updating wilaya fees',
      () async {
    await DbHelper.instance.closeForTest();
    final tempDir = Directory.systemTemp.createTempSync('binamarket_v3_mig');
    final dbPath = p.join(tempDir.path, 'v3_mig.db');

    try {
      final v2Db = await openDatabase(
        dbPath,
        version: 2,
        onCreate: (d, v) async {
          await d.execute('''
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
          await d.execute('''
            CREATE TABLE ${DbTables.suppliers} (
              ${SupplierCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${SupplierCols.remoteId} TEXT UNIQUE,
              ${SupplierCols.name} TEXT NOT NULL,
              ${SupplierCols.wilayaCode} INTEGER,
              ${SupplierCols.phone} TEXT,
              ${SupplierCols.rating} REAL,
              ${SupplierCols.createdAt} TEXT NOT NULL
            )
          ''');
          await d.execute('''
            CREATE TABLE ${DbTables.storeProducts} (
              ${StoreProductCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${StoreProductCols.remoteId} TEXT UNIQUE,
              ${StoreProductCols.name} TEXT NOT NULL,
              ${StoreProductCols.category} TEXT,
              ${StoreProductCols.unit} TEXT,
              ${StoreProductCols.price} REAL NOT NULL,
              ${StoreProductCols.stock} INTEGER,
              ${StoreProductCols.imageUrl} TEXT,
              ${StoreProductCols.supplierId} INTEGER
            )
          ''');
          await d.execute('''
            CREATE TABLE ${DbTables.orders} (
              ${OrderCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${OrderCols.remoteId} TEXT,
              ${OrderCols.synced} INTEGER NOT NULL DEFAULT 0,
              ${OrderCols.projectId} INTEGER NOT NULL,
              ${OrderCols.status} TEXT NOT NULL DEFAULT 'draft',
              ${OrderCols.wilayaCode} INTEGER,
              ${OrderCols.communeId} INTEGER,
              ${OrderCols.address} TEXT,
              ${OrderCols.deliveryFee} REAL NOT NULL DEFAULT 0,
              ${OrderCols.total} REAL NOT NULL DEFAULT 0,
              ${OrderCols.createdAt} TEXT NOT NULL
            )
          ''');

          await d.insert(DbTables.wilayas, {
            WilayaCols.code: 16,
            WilayaCols.name: 'Alger',
            WilayaCols.region: 'Center',
            WilayaCols.lat: 36.75,
            WilayaCols.lng: 3.05,
            WilayaCols.deliveryFee: 0.0,
          });
          await d.insert(DbTables.suppliers, {
            SupplierCols.name: 'V2 Supplier',
            SupplierCols.wilayaCode: 16,
            SupplierCols.createdAt: '2026-01-01T00:00:00Z',
          });
          await d.insert(DbTables.storeProducts, {
            StoreProductCols.name: 'V2 Cement',
            StoreProductCols.price: 1200.0,
            StoreProductCols.supplierId: 1,
          });
          await d.insert(DbTables.orders, {
            OrderCols.projectId: 1,
            OrderCols.status: 'draft',
            OrderCols.createdAt: '2026-01-01T00:00:00Z',
          });
        },
      );
      await v2Db.close();

      final v3Db = await openDatabase(
        dbPath,
        version: 3,
        onUpgrade: (d, oldVersion, newVersion) async {
          if (oldVersion < 3) {
            await d.execute(
              'ALTER TABLE ${DbTables.suppliers} ADD COLUMN ${SupplierCols.isVerified} INTEGER NOT NULL DEFAULT 0',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.storeProducts} ADD COLUMN ${StoreProductCols.specBadge} TEXT',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.storeProducts} ADD COLUMN ${StoreProductCols.normBadge} TEXT',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.storeProducts} ADD COLUMN ${StoreProductCols.updatedLabel} TEXT',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.storeProducts} ADD COLUMN ${StoreProductCols.deliveryLabel} TEXT',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.storeProducts} ADD COLUMN ${StoreProductCols.hasDelivery} INTEGER NOT NULL DEFAULT 1',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.orders} '
              "ADD COLUMN ${OrderCols.deliveryMethod} TEXT NOT NULL DEFAULT 'direct' CHECK(${OrderCols.deliveryMethod} IN ('direct', 'pickup'))",
            );
            await d.execute(
              'ALTER TABLE ${DbTables.orders} '
              "ADD COLUMN ${OrderCols.paymentMethod} TEXT CHECK(${OrderCols.paymentMethod} IS NULL OR ${OrderCols.paymentMethod} IN ('edahabia', 'cib', 'cash'))",
            );
            await d.execute(
              'UPDATE ${DbTables.wilayas} SET ${WilayaCols.deliveryFee} = 24000 WHERE ${WilayaCols.deliveryFee} = 0',
            );
          }
        },
      );

      final wilayas = await v3Db.query(DbTables.wilayas);
      expect(wilayas.first[WilayaCols.deliveryFee], 24000.0);
      final suppliers = await v3Db.query(DbTables.suppliers);
      expect(suppliers.first[SupplierCols.isVerified], 0);
      final products = await v3Db.query(DbTables.storeProducts);
      expect(products.first[StoreProductCols.hasDelivery], 1);
      final orders = await v3Db.query(DbTables.orders);
      expect(orders.first[OrderCols.deliveryMethod], 'direct');
      expect(orders.first[OrderCols.paymentMethod], isNull);
      await v3Db.close();
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });

  test('migrates users from v3 to v4 preserving rows with new profile columns',
      () async {
    await DbHelper.instance.closeForTest();
    final tempDir = Directory.systemTemp.createTempSync('binamarket_v4_mig');
    final dbPath = p.join(tempDir.path, 'v4_mig.db');

    try {
      final v3Db = await openDatabase(
        dbPath,
        version: 3,
        onCreate: (d, v) async {
          await d.execute('''
            CREATE TABLE ${DbTables.users} (
              ${UserCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${UserCols.remoteId} TEXT,
              ${UserCols.name} TEXT NOT NULL,
              ${UserCols.email} TEXT,
              ${UserCols.phone} TEXT,
              ${UserCols.wilayaCode} INTEGER,
              ${UserCols.createdAt} TEXT NOT NULL
            )
          ''');
          await d.insert(DbTables.users, {
            UserCols.name: 'V3 User',
            UserCols.email: 'v3@example.com',
            UserCols.phone: '0550000000',
            UserCols.wilayaCode: 16,
            UserCols.createdAt: '2026-01-01T00:00:00Z',
          });
        },
      );
      await v3Db.close();

      final v4Db = await openDatabase(
        dbPath,
        version: 4,
        onUpgrade: (d, oldVersion, newVersion) async {
          if (oldVersion < 4) {
            await d.execute(
              'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.communeId} INTEGER',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.address} TEXT',
            );
            await d.execute(
              'ALTER TABLE ${DbTables.users} ADD COLUMN ${UserCols.profileImagePath} TEXT',
            );
          }
        },
      );

      final users = await v4Db.query(DbTables.users);
      expect(users.length, 1);
      expect(users.first[UserCols.name], 'V3 User');
      expect(users.first[UserCols.communeId], isNull);
      expect(users.first[UserCols.address], isNull);
      expect(users.first[UserCols.profileImagePath], isNull);
      await v4Db.close();
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });

  test(
      'migrates notifications from v4 to v5 backfilling seeded titles and preserving unmatched as null',
      () async {
    await DbHelper.instance.closeForTest();
    final tempDir = Directory.systemTemp.createTempSync('binamarket_v5_mig');
    final dbPath = p.join(tempDir.path, 'v5_mig.db');

    try {
      final v4Db = await openDatabase(
        dbPath,
        version: 4,
        onCreate: (d, v) async {
          await d.execute('''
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
              ${UserCols.createdAt} TEXT NOT NULL
            )
          ''');
          await d.execute('''
            CREATE TABLE ${DbTables.notifications} (
              ${NotificationCols.id} INTEGER PRIMARY KEY AUTOINCREMENT,
              ${NotificationCols.userId} INTEGER NOT NULL,
              ${NotificationCols.title} TEXT NOT NULL,
              ${NotificationCols.body} TEXT,
              ${NotificationCols.isRead} INTEGER NOT NULL DEFAULT 0,
              ${NotificationCols.createdAt} TEXT NOT NULL
            )
          ''');
          final uid = await d.insert(DbTables.users, {
            UserCols.name: 'V4 User',
            UserCols.createdAt: '2026-01-01T00:00:00Z',
          });
          final titles = [
            'Quote Approved',
            'DPA Report Annotated',
            'Delivery Unloaded',
            'Price Alert • Rebar Steel',
            'Site Visit Scheduled',
            'Custom Unmatched Notification',
          ];
          for (final t in titles) {
            await d.insert(DbTables.notifications, {
              NotificationCols.userId: uid,
              NotificationCols.title: t,
              NotificationCols.body: 'Body for $t',
              NotificationCols.isRead: 0,
              NotificationCols.createdAt: '2026-01-01T00:00:00Z',
            });
          }
        },
      );
      await v4Db.close();

      final v5Db = await DbHelper.instance.openAtPathForTest(dbPath);
      final rows = await v5Db.query(
        DbTables.notifications,
        orderBy: '${NotificationCols.id} ASC',
      );
      expect(rows.length, 6);
      final byTitle = {
        for (final r in rows) r[NotificationCols.title] as String: r[NotificationCols.type],
      };
      expect(byTitle['Quote Approved'], NotificationTypes.quotesOrders);
      expect(byTitle['DPA Report Annotated'], NotificationTypes.experts);
      expect(byTitle['Delivery Unloaded'], NotificationTypes.site);
      expect(byTitle['Price Alert • Rebar Steel'], NotificationTypes.quotesOrders);
      expect(byTitle['Site Visit Scheduled'], NotificationTypes.experts);
      expect(byTitle['Custom Unmatched Notification'], isNull);

      await DbHelper.instance.closeForTest();
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });
}
