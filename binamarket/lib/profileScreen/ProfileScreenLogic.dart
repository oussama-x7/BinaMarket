import 'package:flutter/material.dart';

class ProfileScreenLogic extends ChangeNotifier {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'en';
  String _selectedWilaya = '43 - Mila (northeastern Algeria)';

  bool get notificationsEnabled => _notificationsEnabled;
  String get selectedLanguage => _selectedLanguage;
  String get selectedWilaya => _selectedWilaya;

  String get languageCodeBadge => _selectedLanguage.toUpperCase();

  String get languageSubtitle {
    switch (_selectedLanguage) {
      case 'fr':
        return 'Français (LTR)';
      case 'ar':
        return 'العربية (RTL)';
      case 'en':
      default:
        return 'English (LTR)';
    }
  }

  void setWilaya(String wilaya) {
    if (_selectedWilaya == wilaya) return;
    _selectedWilaya = wilaya;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void setLanguage(String lang) {
    if (_selectedLanguage == lang) return;
    _selectedLanguage = lang;
    notifyListeners();
  }

  void onEditProfile() {
    debugPrint('Edit profile tapped');
  }

  void onMyProjects() {
    debugPrint('My Projects tapped');
  }

  void onNewProject() {
    debugPrint('New construction project tapped');
  }

  void onOrdersAndQuotes() {
    debugPrint('Quotes & market orders tapped');
  }

  void onSelectWilaya() {
    debugPrint('Default wilaya tapped');
  }

  void onSupport() {
    debugPrint('Help & technical support tapped');
  }

  void onAbout() {
    debugPrint('About BinaMarket tapped');
  }

  void onLogout() {
    debugPrint('Sign out tapped');
  }
}
