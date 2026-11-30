import 'package:flutter/material.dart';

import 'project_name_field.dart';
import 'project_type_card.dart';

class ProjectTypeChoice {
  const ProjectTypeChoice({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

class ProjectTypeSelector extends StatelessWidget {
  const ProjectTypeSelector({
    super.key,
    required this.selectedTypeId,
    required this.errorText,
    required this.onSelected,
  });

  static const List<ProjectTypeChoice> choices = <ProjectTypeChoice>[
    ProjectTypeChoice(
      id: 'maison',
      title: 'House',
      subtitle: '2-story, villa',
      icon: Icons.home_work_rounded,
    ),
    ProjectTypeChoice(
      id: 'ecole',
      title: 'School',
      subtitle: 'Educational',
      icon: Icons.school_rounded,
    ),
    ProjectTypeChoice(
      id: 'batiment',
      title: 'Building',
      subtitle: 'Commercial',
      icon: Icons.apartment_rounded,
    ),
  ];

  final String? selectedTypeId;
  final String? errorText;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ProjectFieldLabel(label: 'BUILDING TYPE'),
      const SizedBox(height: 10),
      Row(
        children: choices
            .map((ProjectTypeChoice choice) {
              final bool selected = selectedTypeId == choice.id;
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: choice == choices.last ? 0 : 9,
                  ),
                  child: ProjectTypeCard(
                    title: choice.title,
                    subtitle: choice.subtitle,
                    icon: choice.icon,
                    selected: selected,
                    onTap: () => onSelected(choice.id),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
      ProjectFieldError(message: errorText),
    ],
  );
}
