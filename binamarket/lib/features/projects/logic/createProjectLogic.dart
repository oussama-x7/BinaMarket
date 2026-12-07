import 'package:flutter/material.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';

class CreateProjectLogic extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController(text: 'Villa R+1 Ouled Fayet');
  final areaController = TextEditingController(text: '240');
  final budgetController = TextEditingController(text: '6500000');

  String _buildingType = 'House';
  Wilaya _selectedWilaya = algeriaWilayas[15]; // 16 - Alger
  bool _isEstimating = false;

  String get buildingType => _buildingType;
  Wilaya get selectedWilaya => _selectedWilaya;
  bool get isEstimating => _isEstimating;

  void setBuildingType(String type) {
    if (_buildingType == type) return;
    _buildingType = type;
    notifyListeners();
  }

  void setWilaya(Wilaya wilaya) {
    if (_selectedWilaya.code == wilaya.code) return;
    _selectedWilaya = wilaya;
    notifyListeners();
  }

  Future<bool> estimateProject() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    _isEstimating = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 550));

    _isEstimating = false;
    notifyListeners();
    return true;
  }

  double get parsedArea =>
      double.tryParse(areaController.text.replaceAll(' ', '')) ?? 240.0;

  int get parsedBudget =>
      int.tryParse(budgetController.text.replaceAll(' ', '')) ?? 6500000;

  @override
  void dispose() {
    nameController.dispose();
    areaController.dispose();
    budgetController.dispose();
    super.dispose();
  }
}
