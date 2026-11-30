import 'models/create_project_model.dart';

/// Performs the existing local-only budget allocation calculation.
///
/// The shares are illustrative placeholders and do not represent verified
/// material prices or supplier quotes.
class ProjectEstimator {
  const ProjectEstimator();

  static const List<BudgetShare> distributionWeights = <BudgetShare>[
    BudgetShare(stage: ConstructionStage.grosOeuvre, weight: 52),
    BudgetShare(stage: ConstructionStage.secondOeuvre, weight: 31),
    BudgetShare(stage: ConstructionStage.finitions, weight: 17),
  ];

  List<BudgetAllocation> get initialDistribution => _normalizedPercentages()
      .entries
      .map(
        (MapEntry<ConstructionStage, int> entry) =>
            BudgetAllocation(stage: entry.key, percentage: entry.value),
      )
      .toList(growable: false);

  ProjectEstimate estimate(ProjectInformation information) {
    final Map<ConstructionStage, int> percentages = _normalizedPercentages();
    final List<ConstructionStage> stages = percentages.keys.toList();
    final List<BudgetAllocation> allocations = <BudgetAllocation>[];
    int amountAllocated = 0;

    for (int index = 0; index < stages.length; index++) {
      final ConstructionStage stage = stages[index];
      final int percentage = percentages[stage]!;
      final bool isLast = index == stages.length - 1;
      final int amountDa = isLast
          ? information.allocatedBudgetDa - amountAllocated
          : information.allocatedBudgetDa * percentage ~/ 100;
      amountAllocated += amountDa;
      allocations.add(
        BudgetAllocation(
          stage: stage,
          percentage: percentage,
          amountDa: amountDa,
        ),
      );
    }

    return ProjectEstimate(
      projectInformation: information,
      allocations: allocations,
      allocatedBudgetPerSquareMeterDa:
          information.allocatedBudgetDa ~/ information.surfaceAreaSquareMeters,
    );
  }

  Map<ConstructionStage, int> _normalizedPercentages() {
    final int totalWeight = distributionWeights.fold<int>(
      0,
      (int total, BudgetShare share) => total + share.weight,
    );
    if (totalWeight <= 0 || distributionWeights.isEmpty) {
      return const <ConstructionStage, int>{};
    }

    final Map<ConstructionStage, int> result = <ConstructionStage, int>{};
    int assigned = 0;
    for (int index = 0; index < distributionWeights.length; index++) {
      final BudgetShare share = distributionWeights[index];
      final bool isLast = index == distributionWeights.length - 1;
      final int percentage = isLast
          ? 100 - assigned
          : share.weight * 100 ~/ totalWeight;
      result[share.stage] = percentage;
      assigned += percentage;
    }
    return result;
  }
}
