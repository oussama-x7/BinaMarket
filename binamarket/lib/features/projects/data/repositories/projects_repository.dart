import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/projects/data/models/project_expense_model.dart';
import 'package:binamarket/features/projects/data/models/project_phase_model.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';

class ProjectsRepository {
  final DbHelper _dbHelper;

  ProjectsRepository({DbHelper? dbHelper})
      : _dbHelper = dbHelper ?? DbHelper.instance;

  // --- Projects ---

  Future<List<ProjectModel>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projects,
      orderBy: '${ProjectCols.id} DESC',
    );
    return rows.map(ProjectModel.fromMap).toList();
  }

  Future<ProjectModel?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projects,
      where: '${ProjectCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProjectModel.fromMap(rows.first);
  }

  Future<int> insert(ProjectModel project) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.projects, project.toMap());
  }

  Future<int> update(ProjectModel project) async {
    if (project.id == null) {
      throw ArgumentError('ProjectModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.projects,
      project.toMap(),
      where: '${ProjectCols.id} = ?',
      whereArgs: [project.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.projects,
      where: '${ProjectCols.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Project Phases ---

  Future<List<ProjectPhaseModel>> getAllPhases() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectPhases,
      orderBy: '${ProjectPhaseCols.orderIndex} ASC',
    );
    return rows.map(ProjectPhaseModel.fromMap).toList();
  }

  Future<ProjectPhaseModel?> getPhaseById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectPhases,
      where: '${ProjectPhaseCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProjectPhaseModel.fromMap(rows.first);
  }

  Future<List<ProjectPhaseModel>> getPhasesByProject(int projectId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectPhases,
      where: '${ProjectPhaseCols.projectId} = ?',
      whereArgs: [projectId],
      orderBy: '${ProjectPhaseCols.orderIndex} ASC',
    );
    return rows.map(ProjectPhaseModel.fromMap).toList();
  }

  Future<int> insertPhase(ProjectPhaseModel phase) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.projectPhases, phase.toMap());
  }

  Future<int> updatePhase(ProjectPhaseModel phase) async {
    if (phase.id == null) {
      throw ArgumentError('ProjectPhaseModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.projectPhases,
      phase.toMap(),
      where: '${ProjectPhaseCols.id} = ?',
      whereArgs: [phase.id],
    );
  }

  Future<int> deletePhase(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.projectPhases,
      where: '${ProjectPhaseCols.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Project Expenses ---

  Future<List<ProjectExpenseModel>> getAllExpenses() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectExpenses,
      orderBy: '${ProjectExpenseCols.id} DESC',
    );
    return rows.map(ProjectExpenseModel.fromMap).toList();
  }

  Future<ProjectExpenseModel?> getExpenseById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectExpenses,
      where: '${ProjectExpenseCols.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ProjectExpenseModel.fromMap(rows.first);
  }

  Future<List<ProjectExpenseModel>> getExpensesByProject(int projectId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.projectExpenses,
      where: '${ProjectExpenseCols.projectId} = ?',
      whereArgs: [projectId],
      orderBy: '${ProjectExpenseCols.id} DESC',
    );
    return rows.map(ProjectExpenseModel.fromMap).toList();
  }

  Future<int> insertExpense(ProjectExpenseModel expense) async {
    final db = await _dbHelper.database;
    return db.insert(DbTables.projectExpenses, expense.toMap());
  }

  Future<int> updateExpense(ProjectExpenseModel expense) async {
    if (expense.id == null) {
      throw ArgumentError('ProjectExpenseModel.id must not be null for update');
    }
    final db = await _dbHelper.database;
    return db.update(
      DbTables.projectExpenses,
      expense.toMap(),
      where: '${ProjectExpenseCols.id} = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbTables.projectExpenses,
      where: '${ProjectExpenseCols.id} = ?',
      whereArgs: [id],
    );
  }

  // --- Aggregations ---

  Future<double> getRemainingBudget(int projectId) async {
    final db = await _dbHelper.database;
    final projectRows = await db.query(
      DbTables.projects,
      columns: [ProjectCols.totalBudget],
      where: '${ProjectCols.id} = ?',
      whereArgs: [projectId],
      limit: 1,
    );
    if (projectRows.isEmpty) {
      throw StateError('Project $projectId not found');
    }
    final totalBudget =
        (projectRows.first[ProjectCols.totalBudget] as num? ?? 0).toDouble();

    final sumRows = await db.rawQuery(
      'SELECT COALESCE(SUM(${ProjectExpenseCols.amount}), 0) AS total_spent '
      'FROM ${DbTables.projectExpenses} '
      'WHERE ${ProjectExpenseCols.projectId} = ?',
      [projectId],
    );
    final totalSpent =
        (sumRows.first['total_spent'] as num? ?? 0).toDouble();
    return totalBudget - totalSpent;
  }

  Future<Map<int?, double>> getSpentByPhase(int projectId) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      'SELECT ${ProjectExpenseCols.phaseId}, '
      'COALESCE(SUM(${ProjectExpenseCols.amount}), 0) AS phase_spent '
      'FROM ${DbTables.projectExpenses} '
      'WHERE ${ProjectExpenseCols.projectId} = ? '
      'GROUP BY ${ProjectExpenseCols.phaseId}',
      [projectId],
    );
    final result = <int?, double>{};
    for (final row in rows) {
      final phaseId = row[ProjectExpenseCols.phaseId] as int?;
      final spent = (row['phase_spent'] as num? ?? 0).toDouble();
      result[phaseId] = spent;
    }
    return result;
  }
}
