import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';

class InformationPersonalLogic extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController fullNameController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController addressController;

  late Wilaya _selectedWilaya;
  String? _selectedCommune;
  File? _profileImage;
  final Map<String, List<String>> _communesByWilaya = {};

  InformationPersonalLogic({
    String initialFullName = 'Oussama Bouziane',
    String initialPhone = '0553680175',
    String initialEmail = 'oussama.bouziane@ensia.edu.dz',
    String initialAddress = 'lot 300 DNC , Mila',
    String? initialWilayaLabel,
    String? initialCommune = 'Mila',
    File? initialProfileImage,
  }) {
    fullNameController = TextEditingController(text: initialFullName);
    phoneController = TextEditingController(text: initialPhone);
    emailController = TextEditingController(text: initialEmail);
    addressController = TextEditingController(text: initialAddress);
    _selectedWilaya = _resolveWilaya(initialWilayaLabel);
    _selectedCommune = initialCommune;
    _profileImage = initialProfileImage;
    fullNameController.addListener(notifyListeners);
    _loadCommunes();
  }

  Wilaya _resolveWilaya(String? label) {
    if (label == null || label.isEmpty) return algeriaWilayas[42];
    for (final w in algeriaWilayas) {
      if (w.displayLabel == label || label.startsWith('${w.code} -')) {
        return w;
      }
    }
    return algeriaWilayas[42];
  }

  Wilaya get selectedWilaya => _selectedWilaya;
  String? get selectedCommune => _selectedCommune;
  File? get profileImage => _profileImage;

  List<String> get communesForSelectedWilaya =>
      _communesByWilaya[_selectedWilaya.code] ?? const [];

  Future<void> _loadCommunes() async {
    final raw = await rootBundle.loadString('assets/data/communes.json');
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;

    _communesByWilaya.clear();
    for (final entry in decoded) {
      final map = entry as Map<String, dynamic>;
      final code = map['wilaya_id'].toString().padLeft(2, '0');
      final name = map['name'].toString().trim();
      final list = _communesByWilaya.putIfAbsent(code, () => []);
      if (!list.contains(name)) {
        list.add(name);
      }
    }
    for (final list in _communesByWilaya.values) {
      list.sort();
    }

    final currentList = communesForSelectedWilaya;
    if (currentList.isNotEmpty &&
        (_selectedCommune == null || !currentList.contains(_selectedCommune))) {
      _selectedCommune = currentList.first;
    }
    notifyListeners();
  }

  String get fullName => fullNameController.text.trim().isEmpty
      ? 'Oussama Bouziane'
      : fullNameController.text.trim();

  String get statusLabel =>
      'Individual Member • Wilaya ${_selectedWilaya.code}';

  String get initials {
    final parts = fullName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (picked != null) {
      _profileImage = File(picked.path);
      notifyListeners();
    }
  }

  void setWilaya(Wilaya wilaya) {
    if (_selectedWilaya.code == wilaya.code) return;
    _selectedWilaya = wilaya;
    final communes = communesForSelectedWilaya;
    _selectedCommune = communes.isNotEmpty ? communes.first : null;
    notifyListeners();
  }

  void setCommune(String commune) {
    if (_selectedCommune == commune) return;
    _selectedCommune = commune;
    notifyListeners();
  }

  bool saveChanges() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }
    debugPrint(
      'Saved: $fullName | ${phoneController.text} | ${_selectedWilaya.displayLabel} | $_selectedCommune',
    );
    return true;
  }

  @override
  void dispose() {
    fullNameController.removeListener(notifyListeners);
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }
}
