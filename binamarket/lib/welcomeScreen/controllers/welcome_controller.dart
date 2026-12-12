import 'package:flutter/widgets.dart';

import '../models/onboarding_model.dart';

/// Holds the welcome screen's state: the selected language and the content
/// that goes with it. Uses only Flutter's built-in [ChangeNotifier].
class WelcomeController extends ChangeNotifier {
  WelcomeController({AppLanguage initialLanguage = AppLanguage.en})
      : _language = initialLanguage;

  AppLanguage _language;

  /// Currently selected language.
  AppLanguage get language => _language;

  /// Languages offered by the selector, in display order.
  List<AppLanguage> get availableLanguages => AppLanguage.values;

  /// Text direction for the current language (RTL for Arabic).
  TextDirection get textDirection => _language.textDirection;

  /// Translated content for the current language.
  OnboardingModel get content => OnboardingModel.forLanguage(_language);

  /// Switches language and notifies listeners. No-op if already selected.
  void changeLanguage(AppLanguage language) {
    if (language == _language) return;
    _language = language;
    notifyListeners();
  }
}
