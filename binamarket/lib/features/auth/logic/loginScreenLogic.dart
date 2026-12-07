import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';

class LoginScreenLogic extends ChangeNotifier {
  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  // Login controllers
  final loginIdentifierController = TextEditingController(
    text: '0553 68 01 75',
  );
  final loginPasswordController = TextEditingController(text: 'BinaAlger2026');

  // Register controllers
  final regFullNameController = TextEditingController(text: 'Oussama Bouziane');
  final regContactController = TextEditingController(text: '0553680175');
  final regPasswordController = TextEditingController(text: 'BinaAlger2026');

  bool _isLoginTab = true;
  bool _obscureLoginPassword = true;
  bool _obscureRegPassword = true;

  Wilaya _selectedWilaya = algeriaWilayas[34]; // 35 - Boumerdès
  String? _selectedCommune = 'Zemmouri';
  final Map<String, List<String>> _communesByWilaya = {};

  LoginScreenLogic({bool startOnRegister = false}) {
    _isLoginTab = !startOnRegister;
    regPasswordController.addListener(notifyListeners);
    _loadCommunes();
  }

  bool get isLoginTab => _isLoginTab;
  bool get obscureLoginPassword => _obscureLoginPassword;
  bool get obscureRegPassword => _obscureRegPassword;
  Wilaya get selectedWilaya => _selectedWilaya;
  String? get selectedCommune => _selectedCommune;

  List<String> get communesForSelectedWilaya =>
      _communesByWilaya[_selectedWilaya.code] ?? const ['Zemmouri', 'Boumerdès'];

  int get passwordStrengthLevel {
    final p = regPasswordController.text;
    if (p.length < 6) return 1;
    final hasDigitOrUpper =
        p.contains(RegExp(r'[0-9]')) && p.contains(RegExp(r'[A-Z]'));
    if (p.length >= 8 && hasDigitOrUpper) return 3;
    return 2;
  }

  String get passwordStrengthLabel {
    switch (passwordStrengthLevel) {
      case 1:
        return 'Weak';
      case 2:
        return 'Medium';
      default:
        return 'Strong';
    }
  }

  Future<void> _loadCommunes() async {
    try {
      final raw = await rootBundle.loadString('assets/data/communes.json');
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      _communesByWilaya.clear();
      for (final entry in decoded) {
        final map = entry as Map<String, dynamic>;
        final code = map['wilaya_id'].toString().padLeft(2, '0');
        final name = map['name'].toString().trim();
        final list = _communesByWilaya.putIfAbsent(code, () => []);
        if (!list.contains(name)) list.add(name);
      }
      for (final list in _communesByWilaya.values) {
        list.sort();
      }
      final current = communesForSelectedWilaya;
      if (current.isNotEmpty && !current.contains(_selectedCommune)) {
        _selectedCommune = current.first;
      }
      notifyListeners();
    } catch (_) {
      // Keep fallback commune list
    }
  }

  void switchTab(bool login) {
    if (_isLoginTab == login) return;
    _isLoginTab = login;
    notifyListeners();
  }

  void toggleLoginPassword() {
    _obscureLoginPassword = !_obscureLoginPassword;
    notifyListeners();
  }

  void toggleRegPassword() {
    _obscureRegPassword = !_obscureRegPassword;
    notifyListeners();
  }

  void setWilaya(Wilaya wilaya) {
    if (_selectedWilaya.code == wilaya.code) return;
    _selectedWilaya = wilaya;
    final list = communesForSelectedWilaya;
    _selectedCommune = list.isNotEmpty ? list.first : null;
    notifyListeners();
  }

  void setCommune(String commune) {
    if (_selectedCommune == commune) return;
    _selectedCommune = commune;
    notifyListeners();
  }

  bool submitLogin() => loginFormKey.currentState?.validate() ?? false;

  bool submitRegister() => registerFormKey.currentState?.validate() ?? false;

  @override
  void dispose() {
    loginIdentifierController.dispose();
    loginPasswordController.dispose();
    regFullNameController.dispose();
    regContactController.dispose();
    regPasswordController.dispose();
    super.dispose();
  }
}
