import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/calculator/data/models/calculator_estimate_model.dart';
import 'package:binamarket/features/calculator/data/models/calculator_material_item_model.dart';

class CalculatorRepository {
  final DbHelper _dbHelper;

  CalculatorRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  // --- Estimates ---

  Future<List<CalculatorEstimateModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorEstimates,
      orderBy: '${CalculatorEstimateCols.id} DESC',
    );
    return rows.map(CalculatorEstimateModel.fromMap).toList();
  }

  Future<CalculatorEstimateModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorEstimates,
      where: '${CalculatorEstimateCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CalculatorEstimateModel.fromMap(rows.first);
  }

  Future<int> insert(CalculatorEstimateModel estimate) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.calculatorEstimates, estimate.toMap());
  }

  Future<int> update(CalculatorEstimateModel estimate) async {
    if (estimate.id == null) {
      throw ArgumentError(
        'CalculatorEstimateModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.calculatorEstimates,
      estimate.toMap(),
      where: '${CalculatorEstimateCols.id} = ?',
      whereArgs: [estimate.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.calculatorEstimates,
      where: '${CalculatorEstimateCols.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Material Items ---

  Future<List<CalculatorMaterialItemModel>> getAllItems() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorMaterialItems,
      orderBy: '${CalculatorMaterialItemCols.id} ASC',
    );
    return rows.map(CalculatorMaterialItemModel.fromMap).toList();
  }

  Future<CalculatorMaterialItemModel?> getItemById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorMaterialItems,
      where: '${CalculatorMaterialItemCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CalculatorMaterialItemModel.fromMap(rows.first);
  }

  Future<List<CalculatorMaterialItemModel>> getItemsByEstimate(
    int estimateId,
  ) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorMaterialItems,
      where: '${CalculatorMaterialItemCols.estimateId} = ?',
      whereArgs: [estimateId],
      orderBy: '${CalculatorMaterialItemCols.id} ASC',
    );
    return rows.map(CalculatorMaterialItemModel.fromMap).toList();
  }

  Future<int> insertItem(CalculatorMaterialItemModel item) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.calculatorMaterialItems, item.toMap());
  }

  Future<int> updateItem(CalculatorMaterialItemModel item) async {
    if (item.id == null) {
      throw ArgumentError(
        'CalculatorMaterialItemModel.id must not be null for update',
      );
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.calculatorMaterialItems,
      item.toMap(),
      where: '${CalculatorMaterialItemCols.id} = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.calculatorMaterialItems,
      where: '${CalculatorMaterialItemCols.id} = ?',
      whereArgs: [id],
    );
  }

  Future<List<CalculatorEstimateModel>> getEstimatesByProject(
    int projectId,
  ) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.calculatorEstimates,
      where: '${CalculatorEstimateCols.projectId} = ?',
      whereArgs: [projectId],
      orderBy: '${CalculatorEstimateCols.id} DESC',
    );
    return rows.map(CalculatorEstimateModel.fromMap).toList();
  }

  Future<int> saveEstimateWithItems(
    CalculatorEstimateModel estimate,
    List<CalculatorMaterialItemModel> items,
  ) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final estimateId =
          await txn.insert(DbTables.calculatorEstimates, estimate.toMap());
      for (final item in items) {
        await txn.insert(
          DbTables.calculatorMaterialItems,
          item.copyWith(estimateId: estimateId).toMap(),
        );
      }
      return estimateId;
    });
  }
}
