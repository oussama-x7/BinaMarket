import '../data/mock_project_data.dart';

class ProjectProgressSummary {
  const ProjectProgressSummary({
    required this.overall,
    required this.overallPercent,
    required this.completedPercent,
    required this.inProgressPercent,
    required this.remainingPercent,
  });

  final double overall;
  final int overallPercent;
  final int completedPercent;
  final int inProgressPercent;
  final int remainingPercent;
}

class ProjectTrackingHelpers {
  const ProjectTrackingHelpers._();

  static double overallProgress(TrackedProject project) {
    if (project.phases.isEmpty) return 0;
    final double value = project.phases.fold<double>(
      0,
      (double sum, ConstructionPhase phase) => sum + phase.progress.clamp(0, 1),
    );
    return value / project.phases.length;
  }

  static double completedWork(TrackedProject project) {
    if (project.phases.isEmpty) return 0;
    final int completed = project.phases
        .where(
          (ConstructionPhase phase) =>
              phase.status == ConstructionPhaseStatus.completed,
        )
        .length;
    return completed / project.phases.length;
  }

  static double remainingWork(TrackedProject project) =>
      1 - overallProgress(project);

  static ProjectProgressSummary progressSummary(TrackedProject project) {
    final double overall = overallProgress(project);
    final int overallPercent = (overall * 100).round();
    final int completedPercent = (completedWork(project) * 100).round();
    final int remainingPercent = 100 - overallPercent;
    return ProjectProgressSummary(
      overall: overall,
      overallPercent: overallPercent,
      completedPercent: completedPercent,
      inProgressPercent: 100 - completedPercent - remainingPercent,
      remainingPercent: remainingPercent,
    );
  }

  static List<ProjectExpense> recentExpenses(
    TrackedProject project, {
    int limit = 5,
  }) {
    final List<ProjectExpense> items = List<ProjectExpense>.of(project.expenses)
      ..sort((ProjectExpense a, ProjectExpense b) => b.date.compareTo(a.date));
    return items.take(limit).toList(growable: false);
  }

  static String phaseName(TrackedProject project, String phaseId) {
    for (final ConstructionPhase phase in project.phases) {
      if (phase.id == phaseId) return phase.name;
    }
    return 'Other';
  }

  static String formatAmount(int amountDa) {
    final String digits = amountDa.abs().toString();
    final StringBuffer formatted = StringBuffer();
    for (int index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        formatted.write(',');
      }
      formatted.write(digits[index]);
    }
    return '${amountDa < 0 ? '-' : ''}$formatted DA';
  }

  static String formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_monthName(date.month)} ${date.year}';

  static String _monthName(int month) => const <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];
}
