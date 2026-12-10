import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/projects/logic/createProjectLogic.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/projects/logic/projects_state.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class CreateProjectScreen extends StatefulWidget {
  final VoidCallback onProjectCreated;

  const CreateProjectScreen({super.key, required this.onProjectCreated});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  late final CreateProjectLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = CreateProjectLogic();
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _onSubmit() {
    FocusScope.of(context).unfocus();
    if (!_logic.validate()) return;
    context.read<ProjectsCubit>().createProject(
          name: _logic.nameController.text.trim(),
          buildingTypeLabel: _logic.buildingType,
          wilayaCode: int.parse(_logic.selectedWilaya.code),
          areaM2: _logic.parsedArea,
          totalBudget: _logic.parsedBudget,
        );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocConsumer<ProjectsCubit, ProjectsState>(
          listenWhen: (prev, curr) {
            final created = curr.lastCreatedProjectId != null &&
                prev.lastCreatedProjectId != curr.lastCreatedProjectId;
            final failed = curr.status == ProjectsStatus.failure &&
                curr.errorCode != ProjectsErrorCode.none &&
                curr.errorCode != prev.errorCode;
            return created || failed;
          },
          listener: (context, state) {
            if (state.lastCreatedProjectId != null) {
              context.read<ProjectsCubit>().clearLastCreatedProjectId();
              widget.onProjectCreated();
            } else if (state.status == ProjectsStatus.failure &&
                state.errorCode != ProjectsErrorCode.none) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.errorGeneric)),
              );
            }
          },
          builder: (context, projectsState) {
            final isLoading = projectsState.status == ProjectsStatus.loading;
            return ListenableBuilder(
              listenable: _logic,
              builder: (context, _) {
            return Column(
              children: [
                // Top stack bar
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mineral.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l10n.createProjectTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 18,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        margin: const EdgeInsetsDirectional.only(end: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                // Form body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Form(
                      key: _logic.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Step Progress
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.createProjectStep1Of2,
                                style: textTheme.labelMedium?.copyWith(
                                  color: const Color(0xFF825422),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                l10n.createProject50Complete,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: const LinearProgressIndicator(
                              value: 0.5,
                              minHeight: 6,
                              backgroundColor: AppColors.surfaceContainer,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.casbah,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.createProjectSiteSpecs,
                            style: textTheme.headlineSmall?.copyWith(
                              fontSize: 17,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Building Type 3-col Arched Cards
                          Text(
                            l10n.createProjectBuildingType,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.muted,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _typeCard(
                                  textTheme,
                                  id: 'House',
                                  title: DisplayLabels.buildingType(context, 'House'),
                                  subtitle: l10n.createProjectHouseSub,
                                  icon: Icons.home_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _typeCard(
                                  textTheme,
                                  id: 'School',
                                  title: l10n.createProjectSchool,
                                  subtitle: l10n.createProjectSchoolSub,
                                  icon: Icons.school_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _typeCard(
                                  textTheme,
                                  id: 'Building',
                                  title: DisplayLabels.buildingType(context, 'Building'),
                                  subtitle: l10n.createProjectBuildingSub,
                                  icon: Icons.apartment,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Form Container
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _fieldLabel(
                                  textTheme,
                                  Icons.edit_note,
                                  l10n.createProjectNameLabel,
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _logic.nameController,
                                  decoration: _fieldDeco(
                                    l10n.createProjectNameHint,
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? l10n.createProjectNameError
                                      : null,
                                ),
                                const SizedBox(height: 14),

                                _fieldLabel(
                                  textTheme,
                                  Icons.location_on,
                                  l10n.createProjectWilayaLabel,
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<Wilaya>(
                                  initialValue: _logic.selectedWilaya,
                                  isExpanded: true,
                                  decoration: _fieldDeco(l10n.createProjectWilayaHint),
                                  items: algeriaWilayas
                                      .map(
                                        (w) => DropdownMenuItem(
                                          value: w,
                                          child: Text(
                                            '${w.code} - ${w.name}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (w) {
                                    if (w != null) _logic.setWilaya(w);
                                  },
                                ),
                                const SizedBox(height: 14),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _fieldLabel(
                                            textTheme,
                                            Icons.square_foot,
                                            l10n.createProjectLandArea,
                                          ),
                                          const SizedBox(height: 6),
                                          TextFormField(
                                            controller: _logic.areaController,
                                            keyboardType: TextInputType.number,
                                            decoration: _fieldDeco(
                                              '240',
                                              suffixText: l10n.unitSqm,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _fieldLabel(
                                            textTheme,
                                            Icons.payments,
                                            l10n.createProjectBudget,
                                          ),
                                          const SizedBox(height: 6),
                                          TextFormField(
                                            controller: _logic.budgetController,
                                            keyboardType: TextInputType.number,
                                            decoration: _fieldDeco(
                                              '6500000',
                                              suffixText: l10n.currencyDa,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLow,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          l10n.createProjectEstimateInfo,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: AppColors.muted,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed: isLoading ? null : _onSubmit,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.terracottaDeep,
                                foregroundColor: AppColors.white,
                                shape: const StadiumBorder(),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(l10n.createProjectSubmit),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Casbah Stepped Preview Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF825422),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          l10n.createProjectBreakdownPreview,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                color: AppColors.onSurface,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.ochreFixed,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        l10n.createProjectAuto,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: const Color(0xFF2C1600),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    _phaseTag(
                                      textTheme,
                                      l10n.createProjectStructuralShort,
                                      '52%',
                                      AppColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    _phaseTag(
                                      textTheme,
                                      l10n.createProjectSecondFixShort,
                                      '31%',
                                      const Color(0xFF825422),
                                    ),
                                    const SizedBox(width: 8),
                                    _phaseTag(
                                      textTheme,
                                      l10n.createProjectFinishesShort,
                                      '17%',
                                      AppColors.onSurface,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _typeCard(
    TextTheme textTheme, {
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _logic.buildingType == id;
    return GestureDetector(
      onTap: () => _logic.setBuildingType(id),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceHigh : AppColors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
            bottom: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : AppColors.surfaceContainer,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(999),
                  bottom: Radius.circular(12),
                ),
              ),
              child: Icon(
                icon,
                color: selected ? AppColors.white : AppColors.onSurface,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                color: selected ? AppColors.primary : AppColors.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            Text(
              subtitle,
              style: textTheme.labelSmall?.copyWith(
                color: selected ? AppColors.primary : AppColors.muted,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(TextTheme textTheme, IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDeco(String hint, {String? suffixText}) {
    return InputDecoration(
      hintText: hint,
      suffixText: suffixText,
      filled: true,
      fillColor: AppColors.surfaceLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _phaseTag(
    TextTheme textTheme,
    String title,
    String pct,
    Color pctColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: textTheme.labelSmall?.copyWith(color: AppColors.muted),
            ),
            Text(
              pct,
              style: textTheme.labelLarge?.copyWith(
                color: pctColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
