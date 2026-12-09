import 'package:equatable/equatable.dart';

import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';

enum ProjectsStatus { initial, loading, success, failure }

enum ProjectsErrorCode { none, unexpected }

class ProjectsState extends Equatable {
  final ProjectsStatus status;
  final int? userId;
  final List<ProjectSummary> summaries;
  final int? selectedProjectId;
  final int? lastCreatedProjectId;
  final ProjectsErrorCode errorCode;
  final String? debugError;

  const ProjectsState({
    this.status = ProjectsStatus.initial,
    this.userId,
    this.summaries = const [],
    this.selectedProjectId,
    this.lastCreatedProjectId,
    this.errorCode = ProjectsErrorCode.none,
    this.debugError,
  });

  List<ProjectModel> get projects =>
      summaries.map((s) => s.project).toList(growable: false);

  bool get hasProjects => summaries.isNotEmpty;

  ProjectSummary? get selectedSummary {
    if (summaries.isEmpty) return null;
    if (selectedProjectId != null) {
      for (final s in summaries) {
        if (s.project.id == selectedProjectId) return s;
      }
    }
    return summaries.first;
  }

  ProjectModel? get selectedProject => selectedSummary?.project;

  ProjectsState copyWith({
    ProjectsStatus? status,
    int? userId,
    List<ProjectSummary>? summaries,
    int? selectedProjectId,
    bool clearSelectedProjectId = false,
    int? lastCreatedProjectId,
    bool clearLastCreatedProjectId = false,
    ProjectsErrorCode? errorCode,
    String? debugError,
    bool clearError = false,
  }) {
    return ProjectsState(
      status: status ?? this.status,
      userId: userId ?? this.userId,
      summaries: summaries ?? this.summaries,
      selectedProjectId: clearSelectedProjectId
          ? null
          : (selectedProjectId ?? this.selectedProjectId),
      lastCreatedProjectId: clearLastCreatedProjectId
          ? null
          : (lastCreatedProjectId ?? this.lastCreatedProjectId),
      errorCode: clearError ? ProjectsErrorCode.none : (errorCode ?? this.errorCode),
      debugError: clearError ? null : (debugError ?? this.debugError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        userId,
        summaries.map((s) => '${s.project.id}:${s.totalSpent}:${s.activePhaseName}').toList(),
        selectedProjectId,
        lastCreatedProjectId,
        errorCode,
        debugError,
      ];
}
