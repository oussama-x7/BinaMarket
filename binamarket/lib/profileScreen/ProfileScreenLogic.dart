import 'dart:io';

import 'package:flutter/material.dart';

class ProfileScreenLogic extends ChangeNotifier {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'en';
  String _selectedWilaya = '43 - Mila (northeastern Algeria)';
  String _fullName = 'Oussama Bouziane';
  String _phone = '0553680175';
  String _email = 'oussama.bouziane@ensia.edu.dz';
  String _address = 'lot 300 DNC , Mila';
  String _commune = 'Mila';
  File? _profileImage;

  bool get notificationsEnabled => _notificationsEnabled;
  String get selectedLanguage => _selectedLanguage;
  String get selectedWilaya => _selectedWilaya;
  String get fullName => _fullName;
  String get phone => _phone;
  String get email => _email;
  String get address => _address;
  String get commune => _commune;
  File? get profileImage => _profileImage;

  String get initials {
    final parts = _fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void updateProfile({
    required String fullName,
    required String phone,
    required String email,
    required String address,
    required String wilayaLabel,
    required String commune,
    File? profileImage,
  }) {
    _fullName = fullName;
    _phone = phone;
    _email = email;
    _address = address;
    _selectedWilaya = wilayaLabel;
    _commune = commune;
    _profileImage = profileImage;
    notifyListeners();
  }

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
