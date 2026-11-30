import 'package:flutter/material.dart';

import '../business_logic/budget_calculator.dart';
import '../data/mock_project_data.dart';
import 'project_phase_card.dart';

class RoadmapSection extends StatelessWidget {
  const RoadmapSection({
    super.key,
    required this.phases,
    required this.onViewMaterials,
    required this.onMarkCompleted,
  });

  final List<PhaseBudgetSnapshot> phases;
  final ValueChanged<ConstructionPhase> onViewMaterials;
  final ValueChanged<String> onMarkCompleted;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < phases.length; index++)
        ProjectPhaseCard(
          phase: phases[index].phase,
          number: index + 1,
          spentDa: phases[index].spentDa,
          progressPercent: phases[index].progressPercent,
          isLast: index == phases.length - 1,
          onViewMaterials: () => onViewMaterials(phases[index].phase),
          onMarkCompleted: () =>
              onMarkCompleted(phases[index].phase.id),
        ),
    ],
  );
}
