import 'models/create_project_model.dart';

/// The single source of validation rules for the Create Project form.
class CreateProjectValidator {
  const CreateProjectValidator();

  static const int maxSurfaceAreaSquareMeters = 1000000;
  static const int maxAllocatedBudgetDa = 1000000000000;

  String? validateProjectName(String value) {
    if (value.trim().isEmpty) return 'Saisissez le nom du projet.';
    if (value.trim().length < 3) {
      return 'Le nom doit contenir au moins 3 caractères.';
    }
    return null;
  }

  String? validateProjectType(ProjectType? value) {
    if (value == null) return 'Choisissez un type de bâtiment.';
    return null;
  }

  String? validateWilaya(int? code, Iterable<int> availableCodes) {
    if (code == null || !availableCodes.contains(code)) {
      return 'Sélectionnez la wilaya du chantier.';
    }
    return null;
  }

  String? validateSurfaceArea(String value) {
    final int? surface = parseInteger(value);
    if (surface == null) return 'Saisissez une surface en m².';
    if (surface <= 0) return 'La surface doit être supérieure à 0.';
    if (surface > maxSurfaceAreaSquareMeters) {
      return 'La surface saisie est trop élevée.';
    }
    return null;
  }

  String? validateAllocatedBudget(String value) {
    final int? budget = parseInteger(value);
    if (budget == null) return 'Saisissez un budget en DA.';
    if (budget <= 0) return 'Le budget doit être supérieur à 0 DA.';
    if (budget > maxAllocatedBudgetDa) {
      return 'Le budget saisi est trop élevé.';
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
