import '../../createProject/business_logic/models/create_project_model.dart';

enum ConstructionPhaseStatus { completed, inProgress, upcoming }

enum MaterialOrderStatus {
  pending,
  confirmed,
  inDelivery,
  delivered,
  cancelled,
}

class ConstructionPhase {
  ConstructionPhase({
    required this.id,
    required this.name,
    required this.description,
    required this.budgetPercentage,
    required this.allocatedBudgetDa,
    required this.status,
    required this.progress,
    this.startDate,
    this.expectedCompletionDate,
    this.deliveriesCount = 0,
    List<String> materials = const [],
  }) : materials = List<String>.of(materials);

  final String id;
  final String name;
  final String description;
  final int budgetPercentage;
  final int allocatedBudgetDa;
  ConstructionPhaseStatus status;
  double progress;
  final DateTime? startDate;
  final DateTime? expectedCompletionDate;
  int deliveriesCount;
  final List<String> materials;
}

class ProjectExpense {
  const ProjectExpense({
    required this.id,
    required this.description,
    required this.amountDa,
    required this.date,
    required this.phaseId,
    this.category,
    this.paymentMethod,
  });

  final String id;
  final String description;
  final int amountDa;
  final DateTime date;
  final String phaseId;
  final String? category;
  final String? paymentMethod;
}

class MaterialOrder {
  const MaterialOrder({
    required this.id,
    required this.materialName,
    required this.supplier,
    required this.expectedDelivery,
    required this.status,
    required this.quantity,
    this.notes,
  });

  final String id;
  final String materialName;
  final String supplier;
  final DateTime expectedDelivery;
  final MaterialOrderStatus status;
  final String quantity;
  final String? notes;
}

class TrackedProject {
  TrackedProject({
    required this.id,
    required this.name,
    required this.wilayaCode,
    required this.wilaya,
    required this.municipality,
    required this.totalBudgetDa,
    required this.estimatedMinDa,
    required this.estimatedMaxDa,
    required this.phases,
    required this.expenses,
    required this.materialOrders,
    this.lotNumber,
    this.surfaceAreaSquareMeters,
  });

  final String id;
  String name;
  int wilayaCode;
  String wilaya;
  String municipality;
  String? lotNumber;
  final int? surfaceAreaSquareMeters;
  final int totalBudgetDa;
  final int estimatedMinDa;
  final int estimatedMaxDa;
  final List<ConstructionPhase> phases;
  final List<ProjectExpense> expenses;
  final List<MaterialOrder> materialOrders;

  String get badge => '${wilayaCode.toString().padLeft(2, '0')} W';
}

/// Mock repository. Replace this factory with an API-backed repository later.
class MockProjectData {
  const MockProjectData._();

  static List<TrackedProject> createInitialProjects() => <TrackedProject>[
    _villaBoumerdes(),
    _residenceAlger(),
  ];

  static TrackedProject createFromProjectInformation(
    ProjectInformation information,
  ) {
    final int budget = information.allocatedBudgetDa;
    final int estimatedMin = (budget * 0.94).round();
    final int estimatedMax = (budget * 0.99).round();
    final List<ConstructionPhase> phases = _createPhases(
      totalBudgetDa: budget,
      currentPhaseIndex: 0,
    );
    return TrackedProject(
      id: 'project-${DateTime.now().microsecondsSinceEpoch}',
      name: information.projectName,
      wilayaCode: information.wilaya.code,
      wilaya: information.wilaya.name,
      municipality: '',
      surfaceAreaSquareMeters: information.surfaceAreaSquareMeters,
      totalBudgetDa: budget,
      estimatedMinDa: estimatedMin,
      estimatedMaxDa: estimatedMax,
      phases: phases,
      expenses: <ProjectExpense>[],
      materialOrders: <MaterialOrder>[],
    );
  }

  static TrackedProject _villaBoumerdes() {
    const int budget = 4800000;
    final phases = _createPhases(
      totalBudgetDa: budget,
      currentPhaseIndex: 2,
      progresses: <double>[1, 1, 0.48, 0, 0, 0],
      starts: <int?>[0, 1, 2, null, null, null],
    );
    return TrackedProject(
      id: 'villa-boumerdes',
      name: 'Villa - Boumerdès',
      wilayaCode: 35,
      wilaya: 'Boumerdès',
      municipality: 'Zemmouri',
      lotNumber: 'B-14',
      surfaceAreaSquareMeters: 220,
      totalBudgetDa: budget,
      estimatedMinDa: 4500000,
      estimatedMaxDa: 4750000,
      phases: phases,
      expenses: <ProjectExpense>[
        ProjectExpense(
          id: 'expense-1',
          description: 'Studies and permit fees',
          amountDa: 280000,
          date: DateTime(2026, 1, 14),
          phaseId: 'studies',
          category: 'Permits',
          paymentMethod: 'Bank transfer',
        ),
        ProjectExpense(
          id: 'expense-2',
          description: 'Foundation concrete and labor',
          amountDa: 700000,
          date: DateTime(2026, 3, 6),
          phaseId: 'foundations',
          category: 'Materials and labor',
          paymentMethod: 'Bank transfer',
        ),
        ProjectExpense(
          id: 'expense-3',
          description: 'Reinforcing steel',
          amountDa: 1160000,
          date: DateTime(2026, 5, 22),
          phaseId: 'structural',
          category: 'Materials',
          paymentMethod: 'Cash',
        ),
      ],
      materialOrders: <MaterialOrder>[
        MaterialOrder(
          id: 'BM-8821',
          materialName: 'Reinforcing steel',
          supplier: 'El-Harrach Building Supply',
          expectedDelivery: DateTime.now().add(const Duration(days: 4)),
          status: MaterialOrderStatus.inDelivery,
          quantity: '2.4 tonnes',
          notes: 'For the current structural work phase.',
        ),
        MaterialOrder(
          id: 'BM-7640',
          materialName: 'Cement CPJ 42.5',
          supplier: 'Chlef Cement',
          expectedDelivery: DateTime.now().subtract(const Duration(days: 18)),
          status: MaterialOrderStatus.delivered,
          quantity: '180 bags',
        ),
        MaterialOrder(
          id: 'BM-9102',
          materialName: 'Formwork panels',
          supplier: 'BatiPro',
          expectedDelivery: DateTime.now().add(const Duration(days: 9)),
          status: MaterialOrderStatus.confirmed,
          quantity: '36 panels',
        ),
      ],
    );
  }

  static TrackedProject _residenceAlger() {
    const int budget = 3200000;
    final phases = _createPhases(
      totalBudgetDa: budget,
      currentPhaseIndex: 1,
      progresses: <double>[1, 0.22, 0, 0, 0, 0],
      starts: <int?>[0, 1, null, null, null, null],
    );
    return TrackedProject(
      id: 'residence-alger',
      name: 'Residence - Alger',
      wilayaCode: 16,
      wilaya: 'Algiers',
      municipality: 'Dar El Beïda',
      lotNumber: 'A-08',
      surfaceAreaSquareMeters: 145,
      totalBudgetDa: budget,
      estimatedMinDa: 3000000,
      estimatedMaxDa: 3250000,
      phases: phases,
      expenses: <ProjectExpense>[
        ProjectExpense(
          id: 'expense-a1',
          description: 'Survey and soil study',
          amountDa: 110000,
          date: DateTime(2026, 4, 12),
          phaseId: 'studies',
          category: 'Studies',
        ),
        ProjectExpense(
          id: 'expense-a2',
          description: 'Excavation and footing work',
          amountDa: 250000,
          date: DateTime(2026, 5, 28),
          phaseId: 'foundations',
          category: 'Labor',
        ),
      ],
      materialOrders: <MaterialOrder>[
        MaterialOrder(
          id: 'BM-9306',
          materialName: 'Foundation blocks',
          supplier: 'Alger Matériaux',
          expectedDelivery: DateTime.now().add(const Duration(days: 7)),
          status: MaterialOrderStatus.pending,
          quantity: '420 blocks',
        ),
      ],
    );
  }

  static List<ConstructionPhase> _createPhases({
    required int totalBudgetDa,
    required int currentPhaseIndex,
    List<double>? progresses,
    List<int?>? starts,
  }) {
    const List<String> ids = <String>[
      'studies',
      'foundations',
      'structural',
      'roofing',
      'interior',
      'finishing',
    ];
    const List<String> names = <String>[
      'Studies & Permits',
      'Foundations',
      'Structural Work',
      'Roofing & Waterproofing',
      'Interior Works',
      'Finishing & Exterior',
    ];
    const List<String> descriptions = <String>[
      'Survey, architectural plans and required approvals.',
      'Excavation, footing reinforcement and concrete foundations.',
      'Columns, beams, slabs and structural masonry.',
      'Roof structure, insulation and waterproofing.',
      'Electrical, plumbing, plastering and internal surfaces.',
      'Final finishes, exterior works and handover preparation.',
    ];
    const List<int> percentages = <int>[6, 20, 35, 13, 15, 11];
    const List<List<String>> materials = <List<String>>[
      <String>['Soil study', 'Architectural plans', 'Permit files'],
      <String>['Cement', 'Reinforcing steel', 'Foundation blocks'],
      <String>['Reinforcing steel', 'Cement', 'Formwork panels'],
      <String>['Roof membrane', 'Thermal insulation', 'Drainage outlets'],
      <String>['Electrical cable', 'Plumbing pipe', 'Plaster'],
      <String>['Floor tile', 'Exterior paint', 'Aluminium frames'],
    ];
    final DateTime today = DateTime.now();
    int allocatedSoFar = 0;
    return List<ConstructionPhase>.generate(ids.length, (int index) {
      final int amount = index == ids.length - 1
          ? totalBudgetDa - allocatedSoFar
          : (totalBudgetDa * percentages[index] / 100).round();
      allocatedSoFar += amount;
      final double progress =
          progresses?[index] ??
          (index < currentPhaseIndex
              ? 1
              : index == currentPhaseIndex
              ? 0.08
              : 0);
      return ConstructionPhase(
        id: ids[index],
        name: names[index],
        description: descriptions[index],
        budgetPercentage: percentages[index],
        allocatedBudgetDa: amount,
        status: index < currentPhaseIndex
            ? ConstructionPhaseStatus.completed
            : index == currentPhaseIndex
            ? ConstructionPhaseStatus.inProgress
            : ConstructionPhaseStatus.upcoming,
        progress: progress,
        startDate: starts == null || starts[index] == null
            ? null
            : DateTime(
                today.year,
                today.month - (currentPhaseIndex - starts[index]!),
                1,
              ),
        expectedCompletionDate: DateTime(
          today.year,
          today.month +
              (index <= currentPhaseIndex
                  ? 1 - (currentPhaseIndex - index)
                  : index - currentPhaseIndex + 1),
          1,
        ),
        deliveriesCount: index == currentPhaseIndex ? 3 : 0,
        materials: materials[index],
      );
    }, growable: false);
  }
}
