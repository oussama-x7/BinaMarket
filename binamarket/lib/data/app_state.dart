import 'dart:io';

import 'package:flutter/material.dart';

class ProjectPhaseItem {
  final String id;
  final String name;
  final int percent;
  final int allocatedDa;
  int spentDa;
  String status; // 'completed', 'in_progress', 'upcoming'

  ProjectPhaseItem({
    required this.id,
    required this.name,
    required this.percent,
    required this.allocatedDa,
    required this.spentDa,
    required this.status,
  });
}

class ProjectExpenseItem {
  final String id;
  final String title;
  final String dateLabel;
  final String category;
  final int amountDa;
  final String source; // 'Market' or 'Manual'

  const ProjectExpenseItem({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.category,
    required this.amountDa,
    required this.source,
  });
}

class AppProjectModel {
  final String id;
  final String name;
  final String type; // 'House', 'School', 'Building'
  final String wilayaCode;
  final String wilayaName;
  final String lotLabel;
  final double areaSqm;
  final int totalBudgetDa;
  final List<ProjectPhaseItem> phases;
  final List<ProjectExpenseItem> expenses;

  AppProjectModel({
    required this.id,
    required this.name,
    required this.type,
    required this.wilayaCode,
    required this.wilayaName,
    required this.lotLabel,
    required this.areaSqm,
    required this.totalBudgetDa,
    required this.phases,
    required this.expenses,
  });

  String get badge => '${wilayaCode.padLeft(2, '0')} W';

  int get totalSpentDa =>
      expenses.fold<int>(0, (sum, e) => sum + e.amountDa) + 1888000;

  int get remainingDa =>
      (totalBudgetDa - totalSpentDa).clamp(0, totalBudgetDa);

  double get spentRatio =>
      totalBudgetDa > 0 ? (totalSpentDa / totalBudgetDa).clamp(0.0, 1.0) : 0.0;
}

class AppState extends ChangeNotifier {
  // User profile
  String fullName = 'Oussama Bouziane';
  String phone = '0553680175';
  String email = 'oussama.bouziane@ensia.edu.dz';
  String wilayaLabel = '35 - Boumerdès';
  String commune = 'Zemmouri';
  String address = 'Lot B-14, Zemmouri';
  File? profileImage;

  // Cart & Notifications
  int cartCount = 0;
  int unreadNotifications = 2;

  // Projects
  final List<AppProjectModel> projects = [
    AppProjectModel(
      id: 'proj-1',
      name: 'Villa – Boumerdès',
      type: 'House',
      wilayaCode: '35',
      wilayaName: 'Boumerdès',
      lotLabel: 'Lot B-14',
      areaSqm: 240,
      totalBudgetDa: 4800000,
      phases: [
        ProjectPhaseItem(
          id: 'ph1',
          name: 'Studies & Permits',
          percent: 6,
          allocatedDa: 280000,
          spentDa: 280000,
          status: 'completed',
        ),
        ProjectPhaseItem(
          id: 'ph2',
          name: 'Foundations',
          percent: 20,
          allocatedDa: 980000,
          spentDa: 980000,
          status: 'completed',
        ),
        ProjectPhaseItem(
          id: 'ph3',
          name: 'Structural Work',
          percent: 35,
          allocatedDa: 1680000,
          spentDa: 1200000,
          status: 'in_progress',
        ),
        ProjectPhaseItem(
          id: 'ph4',
          name: 'Roofing & Waterproofing',
          percent: 13,
          allocatedDa: 620000,
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph5',
          name: 'Second Fix',
          percent: 15,
          allocatedDa: 740000,
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph6',
          name: 'Finishes & Exterior',
          percent: 11,
          allocatedDa: 500000,
          spentDa: 0,
          status: 'upcoming',
        ),
      ],
      expenses: [
        const ProjectExpenseItem(
          id: 'exp-1',
          title: 'CPJ 42.5 Cement (100 bags)',
          dateLabel: 'May 18, 2024',
          category: 'Structural Work',
          amountDa: 125000,
          source: 'Market',
        ),
        const ProjectExpenseItem(
          id: 'exp-2',
          title: 'Ground Floor Formwork Labor',
          dateLabel: 'May 16, 2024',
          category: 'Masonry Crew',
          amountDa: 85000,
          source: 'Manual',
        ),
        const ProjectExpenseItem(
          id: 'exp-3',
          title: 'Crushed Sand (2 trucks)',
          dateLabel: 'May 12, 2024',
          category: 'Aggregates',
          amountDa: 42000,
          source: 'Market',
        ),
      ],
    ),
  ];

  String selectedProjectId = 'proj-1';

  AppProjectModel get activeProject => projects.firstWhere(
        (p) => p.id == selectedProjectId,
        orElse: () => projects.first,
      );

  void selectProject(String id) {
    if (selectedProjectId == id) return;
    selectedProjectId = id;
    notifyListeners();
  }

  void updateUserFromAuth({
    required String name,
    required String contact,
    String? wilaya,
    String? communeName,
  }) {
    if (name.trim().isNotEmpty) fullName = name.trim();
    if (contact.contains('@')) {
      email = contact.trim();
    } else if (contact.trim().isNotEmpty) {
      phone = contact.trim();
    }
    if (wilaya != null && wilaya.isNotEmpty) wilayaLabel = wilaya;
    if (communeName != null && communeName.isNotEmpty) commune = communeName;
    notifyListeners();
  }

  void updateProfile({
    required String newFullName,
    required String newPhone,
    required String newEmail,
    required String newAddress,
    required String newWilayaLabel,
    required String newCommune,
    File? newProfileImage,
  }) {
    fullName = newFullName;
    phone = newPhone;
    email = newEmail;
    address = newAddress;
    wilayaLabel = newWilayaLabel;
    commune = newCommune;
    if (newProfileImage != null) profileImage = newProfileImage;
    notifyListeners();
  }

  void addProject({
    required String name,
    required String type,
    required String wilayaCode,
    required String wilayaName,
    required double areaSqm,
    required int budgetDa,
  }) {
    final id = 'proj-${DateTime.now().millisecondsSinceEpoch}';
    final newProject = AppProjectModel(
      id: id,
      name: name,
      type: type,
      wilayaCode: wilayaCode,
      wilayaName: wilayaName,
      lotLabel: 'New Lot',
      areaSqm: areaSqm,
      totalBudgetDa: budgetDa,
      phases: [
        ProjectPhaseItem(
          id: 'ph1',
          name: 'Studies & Permits',
          percent: 6,
          allocatedDa: (budgetDa * 0.06).round(),
          spentDa: 0,
          status: 'in_progress',
        ),
        ProjectPhaseItem(
          id: 'ph2',
          name: 'Foundations',
          percent: 20,
          allocatedDa: (budgetDa * 0.20).round(),
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph3',
          name: 'Structural Work',
          percent: 35,
          allocatedDa: (budgetDa * 0.35).round(),
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph4',
          name: 'Roofing & Waterproofing',
          percent: 13,
          allocatedDa: (budgetDa * 0.13).round(),
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph5',
          name: 'Second Fix',
          percent: 15,
          allocatedDa: (budgetDa * 0.15).round(),
          spentDa: 0,
          status: 'upcoming',
        ),
        ProjectPhaseItem(
          id: 'ph6',
          name: 'Finishes & Exterior',
          percent: 11,
          allocatedDa: (budgetDa * 0.11).round(),
          spentDa: 0,
          status: 'upcoming',
        ),
      ],
      expenses: [],
    );
    projects.add(newProject);
    selectedProjectId = id;
    unreadNotifications++;
    notifyListeners();
  }

  void addExpenseToActiveProject({
    required String title,
    required String category,
    required int amountDa,
    String source = 'Manual',
  }) {
    activeProject.expenses.insert(
      0,
      ProjectExpenseItem(
        id: 'exp-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        dateLabel: 'Today',
        category: category,
        amountDa: amountDa,
        source: source,
      ),
    );
    notifyListeners();
  }

  void completeActivePhase() {
    final phases = activeProject.phases;
    final idx = phases.indexWhere((p) => p.status == 'in_progress');
    if (idx == -1) return;
    phases[idx].status = 'completed';
    phases[idx].spentDa = phases[idx].allocatedDa;
    if (idx + 1 < phases.length) {
      phases[idx + 1].status = 'in_progress';
    }
    notifyListeners();
  }

  void addToCart({int items = 1}) {
    cartCount += items;
    notifyListeners();
  }

  void clearUnreadNotifications() {
    if (unreadNotifications == 0) return;
    unreadNotifications = 0;
    notifyListeners();
  }
}
