import 'package:flutter/material.dart';

import '../app_colors.dart';
import 'business_logic/create_project_controller.dart';
import 'business_logic/data/wilaya_data.dart';
import 'business_logic/models/create_project_model.dart';
import 'widgets/budget_distribution.dart';
import 'widgets/estimate_button.dart';
import 'widgets/estimation_card.dart';
import 'widgets/info_message.dart';
import 'widgets/project_header.dart';
import 'widgets/project_name_field.dart';
import 'widgets/project_type_selector.dart';
import 'widgets/step_progress.dart';
import 'widgets/surface_budget_fields.dart';
import 'widgets/wilaya_selector.dart';

/// First step of the BinaMarket project creation workflow.
class CreateProject extends StatefulWidget {
  const CreateProject({
    super.key,
    this.logic,
    this.onBack,
    this.onProjectReady,
  });

  /// Optional controller injection for an existing flow or a test harness.
  final CreateProjectController? logic;
  final VoidCallback? onBack;

  /// Called with validated project information after the local preview completes.
  final ValueChanged<ProjectInformation>? onProjectReady;

  @override
  State<CreateProject> createState() => _CreateProjectState();
}

/// Alias retained for call sites that prefer an explicit screen suffix.
typedef CreateProjectScreen = CreateProject;

class _CreateProjectState extends State<CreateProject>
    with SingleTickerProviderStateMixin {
  late final CreateProjectController _controller;
  late final bool _ownsController;
  late final AnimationController _entranceController;
  late final Animation<double> _entrance;

  final List<WilayaDisplayOption> _wilayaOptions = WilayaData.wilayas
      .map(
        (WilayaOption item) =>
            WilayaDisplayOption(code: item.code, name: item.name),
      )
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _ownsController = widget.logic == null;
    _controller = widget.logic ?? CreateProjectController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool isWide = constraints.maxWidth >= 940;
          final double horizontalPadding = constraints.maxWidth >= 700
              ? 32
              : 18;
          final double maxContentWidth = isWide ? 1180 : 760;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              14,
              horizontalPadding,
              28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? child) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeTransition(
                        opacity: _entrance,
                        child: ProjectHeader(onBack: _handleBack),
                      ),
                      const SizedBox(height: 18),
                      FadeTransition(
                        opacity: _entrance,
                        child: const StepProgress(),
                      ),
                      const SizedBox(height: 22),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 13, child: _buildFormPanel()),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 10,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.035),
                                  end: Offset.zero,
                                ).animate(_entrance),
                                child: _buildEstimationPanel(),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.035),
                                end: Offset.zero,
                              ).animate(_entrance),
                              child: _buildFormPanel(),
                            ),
                            const SizedBox(height: 20),
                            _buildEstimationPanel(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _buildFormPanel() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 24,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Caractéristiques du chantier',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Quelques informations pour préparer une première répartition de votre budget.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        ProjectTypeSelector(
          selectedTypeId: _controller.selectedProjectType?.name,
          errorText: _controller.projectTypeError,
          onSelected: (String id) =>
              _controller.selectProjectType(ProjectType.values.byName(id)),
        ),
        const SizedBox(height: 19),
        ProjectNameField(
          controller: _controller.projectNameController,
          errorText: _controller.projectNameError,
          onChanged: _controller.updateProjectName,
        ),
        const SizedBox(height: 16),
        WilayaSelector(
          options: _wilayaOptions,
          selectedCode: _controller.selectedWilayaCode,
          errorText: _controller.wilayaError,
          onSelected: _controller.selectWilaya,
        ),
        const SizedBox(height: 16),
        SurfaceBudgetFields(
          surfaceController: _controller.surfaceAreaController,
          budgetController: _controller.budgetController,
          surfaceError: _controller.surfaceAreaError,
          budgetError: _controller.budgetError,
          onSurfaceChanged: _controller.updateSurfaceArea,
          onBudgetChanged: _controller.updateBudget,
        ),
        const SizedBox(height: 15),
        const InfoMessage(),
        const SizedBox(height: 19),
        EstimateButton(
          isLoading: _controller.isCalculating,
          enabled: _controller.canEstimate,
          onPressed: _runEstimate,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: !_controller.canEstimate && !_controller.isCalculating
              ? const Padding(
                  padding: EdgeInsets.only(top: 9),
                  child: Text(
                    'Renseignez les champs obligatoires pour activer l’estimation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (_controller.estimationError != null) ...[
          const SizedBox(height: 10),
          InlineStatusMessage(
            message: _controller.estimationError!,
            color: AppColors.error,
          ),
        ],
        const SizedBox(height: 17),
        const DecorativeSeparator(),
      ],
    ),
  );

  Widget _buildEstimationPanel() {
    final EstimationStatus status = _controller.status;
    final String title = switch (status) {
      EstimationStatus.initial => 'Aperçu de votre budget',
      EstimationStatus.calculating => 'Calcul de votre estimation en cours…',
      EstimationStatus.completed => 'Répartition indicative de votre budget',
      EstimationStatus.error => 'Estimation momentanément indisponible',
    };
    final Color progressColor = status == EstimationStatus.completed
        ? AppColors.success
        : status == EstimationStatus.error
        ? AppColors.error
        : AppColors.primary;
    final ProjectEstimate? estimate = _controller.estimate;
    final List<BudgetDistributionItem> distribution = _controller
        .budgetDistribution
        .map(
          (BudgetAllocation item) => BudgetDistributionItem(
            title: _stageLabel(item.stage),
            percentage: item.percentage,
            amountLabel: item.amountDa == null
                ? null
                : '${formatBudgetAmount(item.amountDa!)} DA',
          ),
        )
        .toList(growable: false);

    return EstimationCard(
      title: title,
      percent: _controller.estimationPercent,
      progress: _controller.estimationProgress,
      description: _controller.estimationDescription,
      progressColor: progressColor,
      distribution: distribution,
      budgetSummary: estimate == null
          ? null
          : '${formatBudgetAmount(estimate.projectInformation.allocatedBudgetDa)} DA',
      budgetPerSquareMeterSummary: estimate == null
          ? null
          : '${formatBudgetAmount(estimate.allocatedBudgetPerSquareMeterDa)} DA',
    );
  }

  Future<void> _runEstimate() async {
    await _controller.estimateProject();
    if (!mounted) return;
    final ProjectEstimate? result = _controller.estimate;
    if (result != null) widget.onProjectReady?.call(result.projectInformation);
  }

  void _handleBack() {
    final VoidCallback? callback = widget.onBack;
    if (callback != null) {
      callback();
    } else {
      Navigator.of(context).maybePop();
    }
  }
}

String _stageLabel(ConstructionStage stage) => switch (stage) {
  ConstructionStage.grosOeuvre => 'Gros œuvre',
  ConstructionStage.secondOeuvre => 'Second œuvre',
  ConstructionStage.finitions => 'Finitions',
};
