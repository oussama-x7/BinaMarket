import 'package:equatable/equatable.dart';

import 'package:binamarket/features/projects/data/models/project_expense_model.dart';
import 'package:binamarket/features/projects/data/models/project_phase_model.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';

enum ProjectTrackingStatus { initial, loading, success, failure }

enum ProjectTrackingErrorCode { none, unexpected }

class ProjectTrackingState extends Equatable {
  final ProjectTrackingStatus status;
  final ProjectModel? project;
  final List<ProjectPhaseModel> phases;
  final List<ProjectExpenseModel> expenses;
  final Map<int?, double> spentByPhase;
  final double remainingBudget;
  final ProjectTrackingErrorCode errorCode;
  final String? debugError;

  const ProjectTrackingState({
    this.status = ProjectTrackingStatus.initial,
    this.project,
    this.phases = const [],
    this.expenses = const [],
    this.spentByPhase = const {},
    this.remainingBudget = 0.0,
    this.errorCode = ProjectTrackingErrorCode.none,
    this.debugError,
  });

  double get totalBudget => project?.totalBudget ?? 0.0;

  double get totalSpent => (totalBudget - remainingBudget).clamp(0.0, totalBudget);

  double get spentRatio =>
      totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;

  ProjectPhaseModel? get activePhase {
    for (final p in phases) {
      if (p.status == 'in_progress') return p;
    }
    return null;
  }

  double spentForPhase(int? phaseId) => spentByPhase[phaseId] ?? 0.0;

  ProjectTrackingState copyWith({
    ProjectTrackingStatus? status,
    ProjectModel? project,
    List<ProjectPhaseModel>? phases,
    List<ProjectExpenseModel>? expenses,
    Map<int?, double>? spentByPhase,
    double? remainingBudget,
    ProjectTrackingErrorCode? errorCode,
    String? debugError,
    bool clearError = false,
  }) {
    return ProjectTrackingState(
      status: status ?? this.status,
      project: project ?? this.project,
      phases: phases ?? this.phases,
      expenses: expenses ?? this.expenses,
      spentByPhase: spentByPhase ?? this.spentByPhase,
      remainingBudget: remainingBudget ?? this.remainingBudget,
      errorCode: clearError
          ? ProjectTrackingErrorCode.none
          : (errorCode ?? this.errorCode),
      debugError: clearError ? null : (debugError ?? this.debugError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        project?.id,
        project?.totalBudget,
        phases
            .map((p) => '${p.id}:${p.status}:${p.progressPercent}:${p.allocatedBudget}')
            .toList(),
        expenses
            .map((e) => '${e.id}:${e.amount}:${e.description}:${e.phaseId}')
            .toList(),
        spentByPhase,
        remainingBudget,
        errorCode,
        debugError,
      ];
}
