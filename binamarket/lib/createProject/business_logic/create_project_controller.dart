import 'dart:async';

import 'package:flutter/widgets.dart';

import 'create_project_validator.dart';
import 'data/wilaya_data.dart';
import 'models/create_project_model.dart';
import 'project_estimator.dart';

/// Owns Create Project form state and coordinates validation and estimation.
class CreateProjectController extends ChangeNotifier {
  CreateProjectController({
    this.validator = const CreateProjectValidator(),
    this.estimator = const ProjectEstimator(),
  });

  final CreateProjectValidator validator;
  final ProjectEstimator estimator;

  final TextEditingController projectNameController = TextEditingController();
  final TextEditingController surfaceAreaController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  static const int maxSurfaceAreaSquareMeters =
      CreateProjectValidator.maxSurfaceAreaSquareMeters;
  static const int maxAllocatedBudgetDa =
      CreateProjectValidator.maxAllocatedBudgetDa;
  static const List<WilayaOption> wilayas = WilayaData.wilayas;
  static const List<BudgetShare> distributionWeights =
      ProjectEstimator.distributionWeights;

  ProjectType? selectedProjectType;
  int? selectedWilayaCode;
  String _projectName = '';
  String _surfaceAreaInput = '';
  String _budgetInput = '';

  String? projectTypeError;
  String? projectNameError;
  String? wilayaError;
  String? surfaceAreaError;
  String? budgetError;

  EstimationStatus status = EstimationStatus.initial;
  double estimationProgress = 0;
  String estimationDescription =
      'Les pourcentages ci-dessous sont un exemple indicatif, sans prix de marché.';
  String? estimationError;
  ProjectInformation? projectInformation;
  ProjectEstimate? estimate;

  final Set<String> _touchedFields = <String>{};
  bool _hasSubmitted = false;
  bool _isDisposed = false;
  bool _isResetting = false;
  int _calculationGeneration = 0;

  String get projectName => _projectName;
  String get surfaceAreaInput => _surfaceAreaInput;
  String get budgetInput => _budgetInput;
  bool get isCalculating => status == EstimationStatus.calculating;
  bool get isFormValid => _collectValidationErrors().isEmpty;
  bool get canEstimate => isFormValid && !isCalculating;
  int get estimationPercent => (estimationProgress * 100).round();

  WilayaOption? get selectedWilaya {
    final int? code = selectedWilayaCode;
    if (code == null) return null;
    for (final WilayaOption wilaya in wilayas) {
      if (wilaya.code == code) return wilaya;
    }
    return null;
  }

  List<BudgetAllocation> get budgetDistribution {
    final ProjectEstimate? completed = estimate;
    if (completed != null) return completed.allocations;
    return estimator.initialDistribution;
  }

  void selectProjectType(ProjectType value) {
    if (selectedProjectType == value) return;
    selectedProjectType = value;
    projectTypeError = null;
    _markChanged('projectType');
  }

  void updateProjectName(String value) {
    _projectName = value;
    if (projectNameController.text != value) {
      projectNameController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    _markChanged('projectName');
  }

  void selectWilaya(int? code) {
    selectedWilayaCode = code;
    _markChanged('wilaya');
  }

  void updateSurfaceArea(String value) {
    if (surfaceAreaController.text != value) {
      surfaceAreaController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    _surfaceAreaInput = _formatIntegerInput(value);
    _updateFormattedController(surfaceAreaController, value, _surfaceAreaInput);
    _markChanged('surfaceArea');
  }

  void updateBudget(String value) {
    if (budgetController.text != value) {
      budgetController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    _budgetInput = _formatIntegerInput(value);
    _updateFormattedController(budgetController, value, _budgetInput);
    _markChanged('budget');
  }

  /// Validates all required fields and publishes errors for the form.
  bool validateForm() {
    _hasSubmitted = true;
    _touchedFields.addAll(_fieldNames);
    _refreshErrors();
    _notify();
    return _collectValidationErrors().isEmpty;
  }

  /// Runs the existing short local-only calculation; no network call is made.
  Future<void> estimateProject() async {
    if (isCalculating || !validateForm()) return;

    final ProjectInformation? prepared = _buildProjectInformation();
    if (prepared == null) return;
    final int generation = ++_calculationGeneration;
    projectInformation = prepared;
    estimate = null;
    estimationError = null;
    status = EstimationStatus.calculating;
    estimationProgress = 0.06;
    estimationDescription = 'Préparation des informations du chantier…';
    _notify();

    const List<(double, String)> steps = <(double, String)>[
      (0.28, 'Vérification de la surface et du budget alloué…'),
      (0.61, 'Répartition indicative des postes de travaux…'),
      (0.86, 'Finalisation de votre aperçu local…'),
    ];

    try {
      for (final (double progress, String description) in steps) {
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (_isDisposed || generation != _calculationGeneration) return;
        estimationProgress = progress;
        estimationDescription = description;
        _notify();
      }
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (_isDisposed || generation != _calculationGeneration) return;

      estimate = estimator.estimate(prepared);
      status = EstimationStatus.completed;
      estimationProgress = 1;
      estimationDescription = 'Aperçu local terminé. Les montants réels dépendent des prix et fournisseurs de votre wilaya.';
      _notify();
    } catch (_) {
      if (_isDisposed || generation != _calculationGeneration) return;
      status = EstimationStatus.error;
      estimationError = 'Une erreur est survenue pendant le calcul local.';
      estimationDescription = estimationError!;
      _notify();
    }
  }

  /// Clears project fields and estimation state for a new project.
  void resetProject() {
    _calculationGeneration++;
    _isResetting = true;
    projectNameController.clear();
    surfaceAreaController.clear();
    budgetController.clear();
    _projectName = '';
    _surfaceAreaInput = '';
    _budgetInput = '';
    selectedProjectType = null;
    selectedWilayaCode = null;
    projectTypeError = null;
    projectNameError = null;
    wilayaError = null;
    surfaceAreaError = null;
    budgetError = null;
    status = EstimationStatus.initial;
    estimationProgress = 0;
    estimationDescription = 'Les pourcentages ci-dessous sont un exemple indicatif, sans prix de marché.';
    estimationError = null;
    projectInformation = null;
    estimate = null;
    _hasSubmitted = false;
    _touchedFields.clear();
    _isResetting = false;
    _notify();
  }

  /// Backwards-compatible method name used by the original screen file.
  void reset() => resetProject();

  void _markChanged(String field) {
    if (_isResetting || _isDisposed) return;
    _touchedFields.add(field);
    _clearPreviousEstimate();
    _refreshErrors();
    _notify();
  }

  void _clearPreviousEstimate() {
    if (status == EstimationStatus.initial && estimate == null) return;
    _calculationGeneration++;
    estimate = null;
    projectInformation = null;
    estimationError = null;
    status = EstimationStatus.initial;
    estimationProgress = 0;
    estimationDescription = 'Les pourcentages ci-dessous sont un exemple indicatif, sans prix de marché.';
  }

  void _refreshErrors() {
    final Map<String, String> errors = _collectValidationErrors();
    projectTypeError = _showError('projectType') ? errors['projectType'] : null;
    projectNameError = _showError('projectName') ? errors['projectName'] : null;
    wilayaError = _showError('wilaya') ? errors['wilaya'] : null;
    surfaceAreaError = _showError('surfaceArea') ? errors['surfaceArea'] : null;
    budgetError = _showError('budget') ? errors['budget'] : null;
  }

  bool _showError(String field) =>
      _hasSubmitted || _touchedFields.contains(field);

  Map<String, String> _collectValidationErrors() => validator.validateForm(
    projectType: selectedProjectType,
    projectName: _projectName,
    wilayaCode: selectedWilayaCode,
    availableWilayaCodes: wilayas.map((WilayaOption item) => item.code),
    surfaceArea: _surfaceAreaInput,
    allocatedBudget: _budgetInput,
  );

  ProjectInformation? _buildProjectInformation() {
    if (_collectValidationErrors().isNotEmpty) return null;
    final int? surface = validator.parseInteger(_surfaceAreaInput);
    final int? budget = validator.parseInteger(_budgetInput);
    final WilayaOption? wilaya = selectedWilaya;
    final ProjectType? type = selectedProjectType;
    if (surface == null || budget == null || wilaya == null || type == null) {
      return null;
    }
    return ProjectInformation(
      projectType: type,
      projectName: _projectName.trim(),
      wilaya: wilaya,
      surfaceAreaSquareMeters: surface,
      allocatedBudgetDa: budget,
    );
  }

  String _formatIntegerInput(String value) {
    final bool isNegative = value.trimLeft().startsWith('-');
    final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return isNegative ? '-' : '';
    return '${isNegative ? '-' : ''}${_groupDigits(digits)}';
  }

  static String groupInteger(int value) {
    final String raw = value.abs().toString();
    return '${value < 0 ? '-' : ''}${_groupDigits(raw)}';
  }

  static String _groupDigits(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(' ');
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }

  void _updateFormattedController(
    TextEditingController controller,
    String original,
    String formatted,
  ) {
    if (original == formatted || _isResetting) return;
    final int oldOffset = controller.selection.extentOffset;
    final int safeOffset = oldOffset.clamp(0, original.length).toInt();
    final int digitsBeforeCursor = original
        .substring(0, safeOffset)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    int newOffset = formatted.startsWith('-') ? 1 : 0;
    int digitsSeen = 0;
    for (int index = newOffset; index < formatted.length; index++) {
      if (RegExp(r'[0-9]').hasMatch(formatted[index])) digitsSeen++;
      if (digitsSeen >= digitsBeforeCursor && digitsBeforeCursor > 0) {
        newOffset = index + 1;
        break;
      }
    }
    if (digitsBeforeCursor == 0) newOffset = formatted.startsWith('-') ? 1 : 0;
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: newOffset.clamp(0, formatted.length),
      ),
    );
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    projectNameController.dispose();
    surfaceAreaController.dispose();
    budgetController.dispose();
    super.dispose();
  }

  static const Set<String> _fieldNames = <String>{
    'projectType',
    'projectName',
    'wilaya',
    'surfaceArea',
    'budget',
  };
}

/// Original name retained as a source-compatible type alias.
typedef CreateProjectLogic = CreateProjectController;
