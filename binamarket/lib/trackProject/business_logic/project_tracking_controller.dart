import 'package:flutter/foundation.dart';

import '../../createProject/business_logic/models/create_project_model.dart';
import '../data/mock_project_data.dart';
import 'budget_calculator.dart';
import 'project_tracking_helpers.dart';

/// Shared in-memory project state used by the header and tracking dashboard.
class ProjectTrackingController extends ChangeNotifier {
  ProjectTrackingController({
    List<TrackedProject>? projects,
    this.budgetCalculator = const BudgetCalculator(),
  }) : _projects = List<TrackedProject>.of(
         projects ?? MockProjectData.createInitialProjects(),
       );

  final BudgetCalculator budgetCalculator;
  final List<TrackedProject> _projects;
  String? _selectedProjectId;

  List<TrackedProject> get projects =>
      List<TrackedProject>.unmodifiable(_projects);
  TrackedProject? get selectedProject {
    if (_projects.isEmpty) return null;
    for (final TrackedProject project in _projects) {
      if (project.id == _selectedProjectId) return project;
    }
    return _projects.first;
  }

  void selectProject(String id) {
    if (!_projects.any((TrackedProject project) => project.id == id)) return;
    if (_selectedProjectId == id) return;
    _selectedProjectId = id;
    notifyListeners();
  }

  TrackedProject addCreatedProject(ProjectInformation information) {
    final TrackedProject project = MockProjectData.createFromProjectInformation(
      information,
    );
    _projects.add(project);
    _selectedProjectId = project.id;
    notifyListeners();
    return project;
  }

  void updateProjectInformation({
    required String projectId,
    String? name,
    String? municipality,
    String? lotNumber,
  }) {
    final TrackedProject? project = _projectById(projectId);
    if (project == null) return;
    if (name != null && name.trim().isNotEmpty) project.name = name.trim();
    if (municipality != null) project.municipality = municipality.trim();
    if (lotNumber != null) {
      project.lotNumber = lotNumber.trim().isEmpty ? null : lotNumber.trim();
    }
    notifyListeners();
  }

  bool addExpense({
    required String projectId,
    required String description,
    required int amountDa,
    required DateTime date,
    required String phaseId,
    String? category,
    String? paymentMethod,
  }) {
    final TrackedProject? project = _projectById(projectId);
    if (project == null ||
        description.trim().isEmpty ||
        amountDa <= 0 ||
        !project.phases.any((ConstructionPhase phase) => phase.id == phaseId)) {
      return false;
    }
    project.expenses.add(
      ProjectExpense(
        id: 'expense-${DateTime.now().microsecondsSinceEpoch}',
        description: description.trim(),
        amountDa: amountDa,
        date: date,
        phaseId: phaseId,
        category: category?.trim().isEmpty == true ? null : category?.trim(),
        paymentMethod: paymentMethod?.trim().isEmpty == true
            ? null
            : paymentMethod?.trim(),
      ),
    );
    notifyListeners();
    return true;
  }

  bool markPhaseCompleted(String projectId, String phaseId) {
    final TrackedProject? project = _projectById(projectId);
    if (project == null) return false;
    final int index = project.phases.indexWhere(
      (ConstructionPhase phase) => phase.id == phaseId,
    );
    if (index < 0) return false;
    final ConstructionPhase phase = project.phases[index];
    if (phase.status != ConstructionPhaseStatus.inProgress) return false;
    phase
      ..status = ConstructionPhaseStatus.completed
      ..progress = 1;
    if (index + 1 < project.phases.length) {
      final ConstructionPhase next = project.phases[index + 1];
      if (next.status == ConstructionPhaseStatus.upcoming) {
        next
          ..status = ConstructionPhaseStatus.inProgress
          ..progress = next.progress == 0 ? 0.05 : next.progress;
      }
    }
    notifyListeners();
    return true;
  }

  int totalSpent(TrackedProject project) =>
      budgetCalculator.totalSpent(project);

  int remainingBudget(TrackedProject project) =>
      budgetCalculator.remainingBudget(project);

  int spentPercent(TrackedProject project) =>
      (budgetCalculator.spentPercentage(project) * 100).round();

  ProjectBudgetStatus budgetStatus(TrackedProject project) =>
      budgetCalculator.statusFor(project);

  List<PhaseBudgetSnapshot> phaseBudgetSummaries(TrackedProject project) =>
      budgetCalculator.phaseSummaries(project);

  BudgetAlertInfo? budgetAlert(TrackedProject project) =>
      budgetCalculator.budgetAlert(project);

  double overallProgress(TrackedProject project) =>
      ProjectTrackingHelpers.overallProgress(project);

  ProjectProgressSummary progressSummary(TrackedProject project) =>
      ProjectTrackingHelpers.progressSummary(project);

  List<ProjectExpense> recentExpenses(
    TrackedProject project, {
    int limit = 5,
  }) => ProjectTrackingHelpers.recentExpenses(project, limit: limit);

  String phaseName(TrackedProject project, String phaseId) =>
      ProjectTrackingHelpers.phaseName(project, phaseId);

  String? get currentProjectId => selectedProject?.id;

  TrackedProject? _projectById(String id) {
    for (final TrackedProject project in _projects) {
      if (project.id == id) return project;
    }
    return null;
  }
}
