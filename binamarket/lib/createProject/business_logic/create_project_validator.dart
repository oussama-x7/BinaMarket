import 'models/create_project_model.dart';

/// The single source of validation rules for the Create Project form.
class CreateProjectValidator {
  const CreateProjectValidator();

  static const int maxSurfaceAreaSquareMeters = 1000000;
  static const int maxAllocatedBudgetDa = 1000000000000;

  String? validateProjectName(String value) {
    if (value.trim().isEmpty) return 'Enter the project name.';
    if (value.trim().length < 3) {
      return 'The name must be at least 3 characters long.';
    }
    return null;
  }

  String? validateProjectType(ProjectType? value) {
    if (value == null) return 'Choose a building type.';
    return null;
  }

  String? validateWilaya(int? code, Iterable<int> availableCodes) {
    if (code == null || !availableCodes.contains(code)) {
      return 'Select the project wilaya.';
    }
    return null;
  }

  String? validateSurfaceArea(String value) {
    final int? surface = parseInteger(value);
    if (surface == null) return 'Enter an area in m².';
    if (surface <= 0) return 'The area must be greater than 0.';
    if (surface > maxSurfaceAreaSquareMeters) {
      return 'The entered area is too large.';
    }
    return null;
  }

  String? validateAllocatedBudget(String value) {
    final int? budget = parseInteger(value);
    if (budget == null) return 'Enter a budget in DZD.';
    if (budget <= 0) return 'The budget must be greater than 0 DZD.';
    if (budget > maxAllocatedBudgetDa) {
      return 'The entered budget is too large.';
    }
    return null;
  }

  Map<String, String> validateForm({
    required ProjectType? projectType,
    required String projectName,
    required int? wilayaCode,
    required Iterable<int> availableWilayaCodes,
    required String surfaceArea,
    required String allocatedBudget,
  }) {
    final Map<String, String> errors = <String, String>{};
    final String? typeError = validateProjectType(projectType);
    final String? nameError = validateProjectName(projectName);
    final String? locationError = validateWilaya(
      wilayaCode,
      availableWilayaCodes,
    );
    final String? surfaceError = validateSurfaceArea(surfaceArea);
    final String? budgetError = validateAllocatedBudget(allocatedBudget);

    if (typeError != null) errors['projectType'] = typeError;
    if (nameError != null) errors['projectName'] = nameError;
    if (locationError != null) errors['wilaya'] = locationError;
    if (surfaceError != null) errors['surfaceArea'] = surfaceError;
    if (budgetError != null) errors['budget'] = budgetError;
    return errors;
  }

  /// Parses the grouped French-style integer string used by the form fields.
  int? parseInteger(String value) => int.tryParse(value.replaceAll(' ', ''));
}
