import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/projects/data/models/project_expense_model.dart';
import 'package:binamarket/features/projects/data/models/project_phase_model.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';

class DefaultPhaseSpec {
  final String name;
  final int percent;
  final String initialStatus;

  const DefaultPhaseSpec({
    required this.name,
    required this.percent,
    required this.initialStatus,
  });
}

class ProjectSummary {
  final ProjectModel project;
  final double totalSpent;
  final double remainingBudget;
  final String? activePhaseName;

  const ProjectSummary({
    required this.project,
    required this.totalSpent,
    required this.remainingBudget,
    this.activePhaseName,
  });
}

class ProjectsRepository {
  final DbHelper _dbHelper;

  /// Reused from AppState's default construction roadmap (6 stages = 100%).
  /// Note: Phase names are currently English literals; localize via l10n keys later.
  static const List<DefaultPhaseSpec> defaultPhases = [
    DefaultPhaseSpec(
      name: 'Studies & Permits',
      percent: 6,
      initialStatus: 'in_progress',
    ),
    DefaultPhaseSpec(
      name: 'Foundations',
      percent: 20,
      initialStatus: 'not_started',
    ),
    DefaultPhaseSpec(
      name: 'Structural Work',
      percent: 35,
      initialStatus: 'not_started',
    ),
    DefaultPhaseSpec(
      name: 'Roofing & Waterproofing',
      percent: 13,
      initialStatus: 'not_started',
    ),
    DefaultPhaseSpec(
      name: 'Second Fix',
      percent: 15,
      initialStatus: 'not_started',
    ),
    DefaultPhaseSpec(
      name: 'Finishes & Exterior',
      percent: 11,
      initialStatus: 'not_started',
    ),
  ];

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

  /// Creates a project and its 6 default phases in a single transaction.
  /// Phase budgets sum exactly to [project.totalBudget] (last phase absorbs rounding).
  Future<int> createProjectWithDefaultPhases(ProjectModel project) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final projectId = await txn.insert(DbTables.projects, project.toMap());
      final totalBudget = project.totalBudget ?? 0.0;
      double allocatedSoFar = 0.0;

      for (int i = 0; i < defaultPhases.length; i++) {
        final spec = defaultPhases[i];
        final isLast = i == defaultPhases.length - 1;
        final double allocated = isLast
            ? (totalBudget - allocatedSoFar)
            : (totalBudget * spec.percent / 100).roundToDouble();
        allocatedSoFar += allocated;

        final phase = ProjectPhaseModel(
          projectId: projectId,
          name: spec.name,
          orderIndex: i,
          allocatedBudget: allocated,
          status: spec.initialStatus,
          progressPercent: 0,
        );
        await txn.insert(DbTables.projectPhases, phase.toMap());
      }
      return projectId;
    });
  }

  /// Mirrors AppState.completeActivePhase: marks the current 'in_progress'
  /// phase as 'done' (100%) and starts the next phase if one exists.
  /// Does nothing (returns 0) when no phase is 'in_progress'.
  Future<int> completeActivePhase(int projectId) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        DbTables.projectPhases,
        where: '${ProjectPhaseCols.projectId} = ?',
        whereArgs: [projectId],
        orderBy: '${ProjectPhaseCols.orderIndex} ASC',
      );
      final phases = rows.map(ProjectPhaseModel.fromMap).toList();
      final idx = phases.indexWhere((p) => p.status == 'in_progress');
      if (idx == -1) return 0;

      int updated = 0;
      updated += await txn.update(
        DbTables.projectPhases,
        {
          ProjectPhaseCols.status: 'done',
          ProjectPhaseCols.progressPercent: 100,
        },
        where: '${ProjectPhaseCols.id} = ?',
        whereArgs: [phases[idx].id],
      );

      if (idx + 1 < phases.length) {
        updated += await txn.update(
          DbTables.projectPhases,
          {ProjectPhaseCols.status: 'in_progress'},
          where: '${ProjectPhaseCols.id} = ?',
          whereArgs: [phases[idx + 1].id],
        );
      }
      return updated;
    });
  }

  /// Single aggregate query (LEFT JOIN + GROUP BY) returning summaries for all
  /// projects owned by [userId] without N+1 queries.
  Future<List<ProjectSummary>> getProjectSummaries(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.*,
             COALESCE(SUM(e.${ProjectExpenseCols.amount}), 0) AS total_spent,
             COALESCE(
               (SELECT ph.${ProjectPhaseCols.name}
                FROM ${DbTables.projectPhases} ph
                WHERE ph.${ProjectPhaseCols.projectId} = p.${ProjectCols.id}
                  AND ph.${ProjectPhaseCols.status} = 'in_progress'
                ORDER BY ph.${ProjectPhaseCols.orderIndex} ASC
                LIMIT 1),
               (SELECT ph2.${ProjectPhaseCols.name}
                FROM ${DbTables.projectPhases} ph2
                WHERE ph2.${ProjectPhaseCols.projectId} = p.${ProjectCols.id}
                ORDER BY ph2.${ProjectPhaseCols.orderIndex} DESC
                LIMIT 1)
             ) AS active_phase_name
      FROM ${DbTables.projects} p
      LEFT JOIN ${DbTables.projectExpenses} e
        ON e.${ProjectExpenseCols.projectId} = p.${ProjectCols.id}
      WHERE p.${ProjectCols.userId} = ?
      GROUP BY p.${ProjectCols.id}
      ORDER BY p.${ProjectCols.id} DESC
      ''',
      [userId],
    );

    return rows.map((row) {
      final project = ProjectModel.fromMap(row);
      final totalSpent = (row['total_spent'] as num? ?? 0).toDouble();
      final totalBudget = project.totalBudget ?? 0.0;
      return ProjectSummary(
        project: project,
        totalSpent: totalSpent,
        remainingBudget: totalBudget - totalSpent,
        activePhaseName: row['active_phase_name'] as String?,
      );
    }).toList();
  }
}
