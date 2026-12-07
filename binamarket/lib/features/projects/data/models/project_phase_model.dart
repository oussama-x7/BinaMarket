import 'package:binamarket/core/database/db_constants.dart';

class ProjectPhaseModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int projectId;
  final String name;
  final int? orderIndex;
  final double? allocatedBudget;
  final String status;
  final int progressPercent;

  const ProjectPhaseModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.projectId,
    required this.name,
    this.orderIndex,
    this.allocatedBudget,
    this.status = 'not_started',
    this.progressPercent = 0,
  });

  factory ProjectPhaseModel.fromMap(Map<String, dynamic> map) {
    return ProjectPhaseModel(
      id: map[ProjectPhaseCols.id] as int?,
      remoteId: map[ProjectPhaseCols.remoteId] as String?,
      synced: (map[ProjectPhaseCols.synced] as int? ?? 0) == 1,
      projectId: map[ProjectPhaseCols.projectId] as int,
      name: map[ProjectPhaseCols.name] as String,
      orderIndex: map[ProjectPhaseCols.orderIndex] as int?,
      allocatedBudget: (map[ProjectPhaseCols.allocatedBudget] as num?)?.toDouble(),
      status: map[ProjectPhaseCols.status] as String? ?? 'not_started',
      progressPercent: map[ProjectPhaseCols.progressPercent] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) ProjectPhaseCols.id: id,
      ProjectPhaseCols.remoteId: remoteId,
      ProjectPhaseCols.synced: synced ? 1 : 0,
      ProjectPhaseCols.projectId: projectId,
      ProjectPhaseCols.name: name,
      ProjectPhaseCols.orderIndex: orderIndex,
      ProjectPhaseCols.allocatedBudget: allocatedBudget,
      ProjectPhaseCols.status: status,
      ProjectPhaseCols.progressPercent: progressPercent,
    };
  }

  ProjectPhaseModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? projectId,
    String? name,
    int? orderIndex,
    double? allocatedBudget,
    String? status,
    int? progressPercent,
  }) {
    return ProjectPhaseModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
      allocatedBudget: allocatedBudget ?? this.allocatedBudget,
      status: status ?? this.status,
      progressPercent: progressPercent ?? this.progressPercent,
    );
  }
}
