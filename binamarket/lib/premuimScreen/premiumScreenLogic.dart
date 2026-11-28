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
    'Immeuble R+3 – Bab Ezzouar (Lot A-02)',
    'Autre terrain non renseigné',
  ];

  static const List<PremiumService> services = [
    PremiumService(
      name: 'Plans architecturaux',
      description: 'Conception de plans de masse, façades et permis de construire conformes DPA.',
      actionLabel: 'Consulter',
      icon: Icons.draw_outlined,
      professionalName: 'Amine Kaci',
    ),
    PremiumService(
      name: 'Conception 3D',
      description: "Rendu volumétrique photoréaliste et optimisation de l'ensoleillement Casbah.",
      actionLabel: 'Explorer',
      icon: Icons.view_in_ar_outlined,
      professionalName: 'Amine Kaci',
    ),
    PremiumService(
      name: 'Consultation professionnelle',
      description: "Visite d'expertise sur votre terrain et étude de sol par ingénieur certifié.",
      actionLabel: 'Programmer',
      icon: Icons.engineering_outlined,
      professionalName: 'Yacine Benali',
    ),
    PremiumService(
      name: 'Estimation détaillée des coûts',
      description: 'Métré quantitatif précis et bordereau des prix unitaires wilaya actualisé.',
      actionLabel: 'Calculer',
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
      role: 'Architecte DPA agréé Ordre',
      location: 'Wilaya 16 - Alger & 35 - Boumerdès',
      expertise: 'Plans de permis · Suivi de chantier · Modélisation 3D',
      availability: 'Disponible dès lundi',
      serviceName: 'Plans architecturaux',
    ),
    PremiumProfessional(
      name: 'Yacine Benali',
      initials: 'YB',
      rating: 5.0,
      reviewCount: 42,
      role: 'Ingénieur en Génie Civil (CTC)',
      location: 'Wilaya 35 - Boumerdès (Local)',
      expertise: 'Calcul structure · Ferraillage · Suivi fondations',
      availability: 'Déplacement sur site',
      serviceName: 'Consultation professionnelle',
    ),
    PremiumProfessional(
      name: 'Samia Mansouri',
      initials: 'SM',
      rating: 4.8,
      reviewCount: 19,
      role: 'Économiste de la construction',
      location: "Toute l'Algérie (À distance)",
      expertise: 'Audit budgétaire · Bordereaux prix · Optimisation métrés',
      availability: 'Dossier sous 48h',
      serviceName: 'Estimation détaillée des coûts',
    ),
  ];

  static const String initialBrief =
      "Je souhaite réviser les plans du R+1 et adapter la toiture terrasse selon les normes d'ensoleillement de Boumerdès.";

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
