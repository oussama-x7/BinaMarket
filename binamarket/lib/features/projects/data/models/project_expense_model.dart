import 'package:binamarket/core/database/db_constants.dart';

class ProjectExpenseModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int projectId;
  final int? phaseId;
  final double amount;
  final String? description;
  final String expenseDate;

  const ProjectExpenseModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.projectId,
    this.phaseId,
    required this.amount,
    this.description,
    required this.expenseDate,
  });

  factory ProjectExpenseModel.fromMap(Map<String, dynamic> map) {
    return ProjectExpenseModel(
      id: map[ProjectExpenseCols.id] as int?,
      remoteId: map[ProjectExpenseCols.remoteId] as String?,
      synced: (map[ProjectExpenseCols.synced] as int? ?? 0) == 1,
      projectId: map[ProjectExpenseCols.projectId] as int,
      phaseId: map[ProjectExpenseCols.phaseId] as int?,
      amount: (map[ProjectExpenseCols.amount] as num).toDouble(),
      description: map[ProjectExpenseCols.description] as String?,
      expenseDate: map[ProjectExpenseCols.expenseDate] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) ProjectExpenseCols.id: id,
      ProjectExpenseCols.remoteId: remoteId,
      ProjectExpenseCols.synced: synced ? 1 : 0,
      ProjectExpenseCols.projectId: projectId,
      ProjectExpenseCols.phaseId: phaseId,
      ProjectExpenseCols.amount: amount,
      ProjectExpenseCols.description: description,
      ProjectExpenseCols.expenseDate: expenseDate,
    };
  }

  ProjectExpenseModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? projectId,
    int? phaseId,
    double? amount,
    String? description,
    String? expenseDate,
  }) {
    return ProjectExpenseModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      projectId: projectId ?? this.projectId,
      phaseId: phaseId ?? this.phaseId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      expenseDate: expenseDate ?? this.expenseDate,
    );
  }
}
