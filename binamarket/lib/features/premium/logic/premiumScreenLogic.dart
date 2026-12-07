// ignore_for_file: file_names

import 'package:flutter/material.dart';

enum PremiumScreenFrame { catalogue, request }

enum PremiumContactMode { phone, whatsapp }

class PremiumService {
  const PremiumService({
    required this.name,
    required this.description,
    required this.actionLabel,
    required this.icon,
    required this.professionalName,
  });

  final String name;
  final String description;
  final String actionLabel;
  final IconData icon;
  final String professionalName;
}

class PremiumProfessional {
  const PremiumProfessional({
    required this.name,
    required this.initials,
    required this.rating,
    required this.reviewCount,
    required this.role,
    required this.location,
    required this.expertise,
    required this.availability,
    required this.serviceName,
  });

  final String name;
  final String initials;
  final double rating;
  final int reviewCount;
  final String role;
  final String location;
  final String expertise;
  final String availability;
  final String serviceName;
}

class PremiumRequest {
  const PremiumRequest({
    required this.service,
    required this.professional,
    required this.project,
    required this.brief,
    required this.contactMode,
  });

  final PremiumService service;
  final PremiumProfessional professional;
  final String project;
  final String brief;
  final PremiumContactMode contactMode;
}

class PremiumScreenLogic extends ChangeNotifier {
  static const List<String> projects = [
    'Villa – Boumerdès (Lot B-14)',
    'R+3 Building – Bab Ezzouar (Lot A-02)',
    'Other unlisted site',
  ];

  static const List<PremiumService> services = [
    PremiumService(
      name: 'Architectural Plans',
      description: 'Site plans, facades, and DPA-compliant building permits.',
      actionLabel: 'Consult',
      icon: Icons.draw_outlined,
      professionalName: 'Amine Kaci',
    ),
    PremiumService(
      name: '3D Design',
      description: 'Photorealistic 3D rendering and Casbah sunlight optimization.',
      actionLabel: 'Explore',
      icon: Icons.view_in_ar_outlined,
      professionalName: 'Amine Kaci',
    ),
    PremiumService(
      name: 'Professional Consultation',
      description: 'On-site expert visit and soil study by a certified engineer.',
      actionLabel: 'Schedule',
      icon: Icons.engineering_outlined,
      professionalName: 'Yacine Benali',
    ),
    PremiumService(
      name: 'Detailed Cost Estimation',
      description: 'Accurate quantity takeoff and updated wilaya unit price schedule.',
      actionLabel: 'Calculate',
      icon: Icons.calculate_outlined,
      professionalName: 'Samia Mansouri',
    ),
  ];

  static const List<PremiumProfessional> professionals = [
    PremiumProfessional(
      name: 'Amine Kaci',
      initials: 'AK',
      rating: 4.9,
      reviewCount: 28,
      role: 'Board-Certified DPA Architect',
      location: 'Wilaya 16 - Algiers & 35 - Boumerdès',
      expertise: 'Permit plans · Site supervision · 3D modeling',
      availability: 'Available Monday',
      serviceName: 'Architectural Plans',
    ),
    PremiumProfessional(
      name: 'Yacine Benali',
      initials: 'YB',
      rating: 5.0,
      reviewCount: 42,
      role: 'Civil Engineering Specialist (CTC)',
      location: 'Wilaya 35 - Boumerdès (Local)',
      expertise: 'Structural calc · Rebar · Foundation inspection',
      availability: 'On-site visits',
      serviceName: 'Professional Consultation',
    ),
    PremiumProfessional(
      name: 'Samia Mansouri',
      initials: 'SM',
      rating: 4.8,
      reviewCount: 19,
      role: 'Construction Quantity Surveyor',
      location: 'All Algeria (Remote)',
      expertise: 'Budget audit · Price schedules · Quantity optimization',
      availability: 'Report in 48h',
      serviceName: 'Detailed Cost Estimation',
    ),
  ];

  static const String initialBrief =
      'I would like to review the 1st-floor plans and adapt the flat roof to Boumerdès sunlight standards.';

  PremiumScreenFrame _frame = PremiumScreenFrame.catalogue;
  PremiumContactMode _contactMode = PremiumContactMode.phone;
  PremiumService _selectedService = services.first;
  PremiumProfessional _selectedProfessional = professionals.first;
  String _selectedProject = projects.first;
  String _requestBrief = initialBrief;
  PremiumRequest? _lastSubmittedRequest;

  PremiumScreenFrame get frame => _frame;
  PremiumContactMode get contactMode => _contactMode;
  PremiumService get selectedService => _selectedService;
  PremiumProfessional get selectedProfessional => _selectedProfessional;
  String get selectedProject => _selectedProject;
  String get requestBrief => _requestBrief;
  PremiumRequest? get lastSubmittedRequest => _lastSubmittedRequest;

  void showCatalogue() {
    if (_frame == PremiumScreenFrame.catalogue) return;
    _frame = PremiumScreenFrame.catalogue;
    notifyListeners();
  }

  void showRequestForm() {
    _frame = PremiumScreenFrame.request;
    notifyListeners();
  }

  void requestService(PremiumService service) {
    _selectedService = service;
    _selectedProfessional = professionalFor(service.professionalName);
    _frame = PremiumScreenFrame.request;
    notifyListeners();
  }

  void requestProfessional(PremiumProfessional professional) {
    _selectedProfessional = professional;
    _selectedService = services.firstWhere(
      (service) => service.name == professional.serviceName,
    );
    _frame = PremiumScreenFrame.request;
    notifyListeners();
  }

  void selectProject(String project) {
    if (!projects.contains(project)) return;
    _selectedProject = project;
    notifyListeners();
  }

  void selectContactMode(PremiumContactMode mode) {
    if (_contactMode == mode) return;
    _contactMode = mode;
    notifyListeners();
  }

  void updateRequestBrief(String brief) {
    _requestBrief = brief;
  }

  PremiumRequest submitRequest() {
    final request = PremiumRequest(
      service: _selectedService,
      professional: _selectedProfessional,
      project: _selectedProject,
      brief: _requestBrief.trim(),
      contactMode: _contactMode,
    );
    _lastSubmittedRequest = request;
    _frame = PremiumScreenFrame.catalogue;
    notifyListeners();
    return request;
  }

  static PremiumProfessional professionalFor(String name) {
    return professionals.firstWhere(
      (professional) => professional.name == name,
    );
  }
}
