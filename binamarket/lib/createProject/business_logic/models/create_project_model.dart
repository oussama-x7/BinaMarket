/// Categories supported by the first step of project creation.
enum ProjectType { maison, ecole, batiment }

/// State of the local, illustrative estimation workflow.
enum EstimationStatus { initial, calculating, completed, error }

/// Structured Algerian Wilaya option with its administrative code.
class WilayaOption {
  const WilayaOption({required this.code, required this.name});

  final int code;
  final String name;

  String get label => '${code.toString().padLeft(2, '0')} - $name';
}

/// Validated project information prepared for the next workflow step.
class ProjectInformation {
  const ProjectInformation({
    required this.projectType,
    required this.projectName,
    required this.wilaya,
    required this.surfaceAreaSquareMeters,
    required this.allocatedBudgetDa,
  });

  final ProjectType projectType;
  final String projectName;
  final WilayaOption wilaya;
  final int surfaceAreaSquareMeters;
  final int allocatedBudgetDa;
}

enum ConstructionStage { grosOeuvre, secondOeuvre, finitions }

/// Configurable illustrative ratio; it is not a market-price coefficient.
class BudgetShare {
  const BudgetShare({required this.stage, required this.weight});

  final ConstructionStage stage;
  final int weight;
}

/// One normalized part of the indicative budget distribution.
class BudgetAllocation {
  const BudgetAllocation({
    required this.stage,
    required this.percentage,
    this.amountDa,
  });

  final ConstructionStage stage;
  final int percentage;
  final int? amountDa;
}

/// Result of splitting the user's budget; it contains no live price quote.
class ProjectEstimate {
  ProjectEstimate({
    required this.projectInformation,
    required List<BudgetAllocation> allocations,
    required this.allocatedBudgetPerSquareMeterDa,
  }) : allocations = List<BudgetAllocation>.unmodifiable(allocations);

  final ProjectInformation projectInformation;
  final List<BudgetAllocation> allocations;
  final int allocatedBudgetPerSquareMeterDa;
}
