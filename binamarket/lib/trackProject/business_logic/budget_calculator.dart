import '../data/mock_project_data.dart';

enum ProjectBudgetStatus { withinBudget, warning, overBudget }

class PhaseBudgetSnapshot {
  const PhaseBudgetSnapshot({
    required this.phase,
    required this.spentDa,
    required this.remainingDa,
    required this.spentRatio,
    required this.spentPercent,
    required this.progressPercent,
  });

  final ConstructionPhase phase;
  final int spentDa;
  final int remainingDa;
  final double spentRatio;
  final int spentPercent;
  final int progressPercent;
}

class BudgetAlertInfo {
  const BudgetAlertInfo({
    required this.phase,
    required this.spentDa,
    required this.spentRatio,
    required this.spentPercent,
    required this.isOverBudget,
    required this.overBudgetAmountDa,
  });

  final ConstructionPhase phase;
  final int spentDa;
  final double spentRatio;
  final int spentPercent;
  final bool isOverBudget;
  final int overBudgetAmountDa;
}

class BudgetCalculator {
  const BudgetCalculator({
    this.warningThreshold = 0.85,
    this.criticalThreshold = 1,
  });

  final double warningThreshold;
  final double criticalThreshold;

  int totalSpent(TrackedProject project) => project.expenses.fold<int>(
    0,
    (int total, ProjectExpense expense) => total + expense.amountDa,
  );

  int remainingBudget(TrackedProject project) =>
      project.totalBudgetDa - totalSpent(project);

  double spentPercentage(TrackedProject project) {
    if (project.totalBudgetDa <= 0) return 0;
    return totalSpent(project) / project.totalBudgetDa;
  }

  List<PhaseBudgetSnapshot> phaseSummaries(TrackedProject project) =>
      project.phases
          .map((ConstructionPhase phase) {
            final int spent = phaseSpent(project, phase.id);
            return PhaseBudgetSnapshot(
              phase: phase,
              spentDa: spent,
              remainingDa: phase.allocatedBudgetDa - spent,
              spentRatio: phase.allocatedBudgetDa <= 0
                  ? 0
                  : spent / phase.allocatedBudgetDa,
              spentPercent: phase.allocatedBudgetDa <= 0
                  ? 0
                  : (spent / phase.allocatedBudgetDa * 100).round(),
              progressPercent: (phase.progress * 100).round(),
            );
          })
          .toList(growable: false);

  int phaseSpent(TrackedProject project, String phaseId) => project.expenses
      .where((ProjectExpense expense) => expense.phaseId == phaseId)
      .fold<int>(
        0,
        (int total, ProjectExpense expense) => total + expense.amountDa,
      );

  double phaseSpentPercentage(TrackedProject project, ConstructionPhase phase) {
    if (phase.allocatedBudgetDa <= 0) return 0;
    return phaseSpent(project, phase.id) / phase.allocatedBudgetDa;
  }

  ProjectBudgetStatus statusFor(TrackedProject project) {
    final int spent = totalSpent(project);
    if (spent > project.totalBudgetDa) return ProjectBudgetStatus.overBudget;
    if (spentPercentage(project) >= warningThreshold ||
        project.estimatedMaxDa > project.totalBudgetDa) {
      return ProjectBudgetStatus.warning;
    }
    return ProjectBudgetStatus.withinBudget;
  }

  ConstructionPhase? phaseWithBudgetAlert(TrackedProject project) =>
      budgetAlert(project)?.phase;

  BudgetAlertInfo? budgetAlert(TrackedProject project) {
    for (final PhaseBudgetSnapshot summary in phaseSummaries(project)) {
      if (summary.spentRatio > criticalThreshold ||
          (summary.phase.status != ConstructionPhaseStatus.completed &&
              summary.spentRatio >= warningThreshold)) {
        return BudgetAlertInfo(
          phase: summary.phase,
          spentDa: summary.spentDa,
          spentRatio: summary.spentRatio,
          spentPercent: summary.spentPercent,
          isOverBudget: summary.spentRatio > criticalThreshold,
          overBudgetAmountDa:
              summary.spentDa - summary.phase.allocatedBudgetDa,
        );
      }
    }
    return null;
  }

  bool isPhaseOverBudget(TrackedProject project, ConstructionPhase phase) =>
      phaseSpentPercentage(project, phase) > criticalThreshold;
}
