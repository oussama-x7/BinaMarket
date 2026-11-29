import 'package:flutter/widgets.dart';

import '../models/register_model.dart';
import 'auth_validator.dart';

enum PasswordStrength { weak, medium, strong }

enum RegistrationSubmissionStatus { idle, loading, success, error, unavailable }

typedef RegistrationAction = Future<void> Function(RegisterModel registration);

/// Owns registration state, location selection, validation, and submission.
class RegisterController extends ChangeNotifier {
  RegisterController({
    this.validator = const AuthValidator(),
    this.register,
  }) {
    fullNameController.addListener(_handleFullNameEdit);
    contactController.addListener(_handleContactEdit);
    passwordController.addListener(_handlePasswordEdit);
    customCommuneController.addListener(_handleCustomCommuneEdit);
  }

  final AuthValidator validator;
  final RegistrationAction? register;
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController customCommuneController = TextEditingController();

  static const String otherCommuneOption = 'Other / not listed';

  /// Official 2026 wilaya list. Commune lists below are illustrative samples.
  static const List<String> wilayas = <String>[
    'Adrar',
    'Chlef',
    'Laghouat',
    'Oum El Bouaghi',
    'Batna',
    'Béjaïa',
    'Biskra',
    'Béchar',
    'Blida',
    'Bouira',
    'Tamanrasset',
    'Tébessa',
    'Tlemcen',
    'Tiaret',
    'Tizi Ouzou',
    'Algiers',
    'Djelfa',
    'Jijel',
    'Sétif',
    'Saïda',
    'Skikda',
    'Sidi Bel Abbès',
    'Annaba',
    'Guelma',
    'Constantine',
    'Médéa',
    'Mostaganem',
    'M’Sila',
    'Mascara',
    'Ouargla',
    'Oran',
    'El Bayadh',
    'Illizi',
    'Bordj Bou Arréridj',
    'Boumerdès',
    'El Tarf',
    'Tindouf',
    'Tissemsilt',
    'El Oued',
    'Khenchela',
    'Souk Ahras',
    'Tipaza',
    'Mila',
    'Aïn Defla',
    'Naâma',
    'Aïn Témouchent',
    'Ghardaïa',
    'Relizane',
    'Timimoun',
    'Bordj Badji Mokhtar',
    'Ouled Djellal',
    'Béni Abbès',
    'In Salah',
    'In Guezzam',
    'Touggourt',
    'Djanet',
    'El M’Ghair',
    'El Meniaa',
    'Aflou',
    'Barika',
    'Ksar Chellala',
    'Aïn Oussera',
    'Messaad',
    'Bou Saâda',
    'El Abiodh Sidi Cheikh',
    'El Qantara',
    'Bir El Ater',
    'Ksar El Boukhari',
    'El Aricha',
  ];

  /// Expand this map with a verified commune directory when one is available.
  static const Map<String, List<String>>
  sampleCommunes = <String, List<String>>{
    'Algiers': <String>[
      'Algiers Centre',
      'Bab El Oued',
      'Bab Ezzouar',
      'Hydra',
      'Kouba',
    ],
    'Annaba': <String>['Annaba', 'El Bouni', 'Berrahal', 'Seraidi'],
    'Béjaïa': <String>['Béjaïa', 'Akbou', 'El Kseur', 'Tichy'],
    'Biskra': <String>['Biskra', 'Tolga', 'Sidi Okba', 'Ourlal'],
    'Blida': <String>['Blida', 'Boufarik', 'Béni Tamou', 'Ouled Yaïch'],
    'Constantine': <String>[
      'Constantine',
      'El Khroub',
      'Hamma Bouziane',
      'Didouche Mourad',
    ],
    'Oran': <String>['Oran', 'Bir El Djir', 'Es Sénia', 'Arzew', 'Aïn El Turk'],
    'Ouargla': <String>['Ouargla', 'Hassi Messaoud', 'Rouissat', 'N’Goussa'],
    'Sétif': <String>['Sétif', 'El Eulma', 'Aïn Arnat', 'Bougaa'],
    'Tizi Ouzou': <String>[
      'Tizi Ouzou',
      'Draâ Ben Khedda',
      'Azazga',
      'Tigzirt',
    ],
  };

  String? selectedWilaya;
  String? selectedCommune;
  String? fullNameError;
  String? contactError;
  String? passwordError;
  String? wilayaError;
  String? communeError;
  String? statusMessage;
  PasswordStrength? passwordStrength;
  bool isPasswordVisible = false;
  RegistrationSubmissionStatus status = RegistrationSubmissionStatus.idle;
  bool _isDisposed = false;

  bool get isLoading => status == RegistrationSubmissionStatus.loading;
  bool get isOtherCommuneSelected => selectedCommune == otherCommuneOption;
  int get passwordStrengthLevel =>
      passwordStrength == null ? 0 : passwordStrength!.index + 1;

  List<String> get availableCommunes {
    final String? wilaya = selectedWilaya;
    if (wilaya == null) return const <String>[];
    return <String>[
      ...(sampleCommunes[wilaya] ?? const <String>[]),
      otherCommuneOption,
    ];
  }

  String get _communeValue {
    if (isOtherCommuneSelected) return customCommuneController.text.trim();
    return selectedCommune ?? '';
  }

  void _handleFullNameEdit() {
    fullNameError = null;
    _clearStatus();
    _notify();
  }

  void _handleContactEdit() {
    contactError = null;
    _clearStatus();
    _notify();
  }

  void _handlePasswordEdit() {
    passwordError = null;
    passwordStrength = _calculatePasswordStrength(passwordController.text);
    _clearStatus();
    _notify();
  }

  void _handleCustomCommuneEdit() {
    communeError = null;
    _clearStatus();
    _notify();
  }

  void _clearStatus() {
    statusMessage = null;
    status = RegistrationSubmissionStatus.idle;
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    _notify();
  }

  void selectWilaya(String? value) {
    if (value == selectedWilaya) return;
    selectedWilaya = value;
    selectedCommune = null;
    customCommuneController.clear();
    wilayaError = null;
    communeError = null;
    _clearStatus();
    _notify();
  }

  void selectCommune(String? value) {
    selectedCommune = value;
    customCommuneController.clear();
    communeError = null;
    _clearStatus();
    _notify();
  }

  bool validate() {
    fullNameError = validator.validateFullName(fullNameController.text);
    contactError = validator.validateEmailOrAlgerianPhone(
      contactController.text,
    );
    passwordError = validator.validatePassword(passwordController.text);
    wilayaError = validator.validateWilaya(selectedWilaya, wilayas);
    communeError = validator.validateCommune(
      selectedCommune == otherCommuneOption ? _communeValue : selectedCommune,
    );
    _clearStatus();
    _notify();
    return fullNameError == null &&
        contactError == null &&
        passwordError == null &&
        wilayaError == null &&
        communeError == null;
  }

  RegisterModel? buildRegistrationModel() {
    if (!validate()) return null;
    return RegisterModel(
      fullName: fullNameController.text.trim().replaceAll(RegExp(r'\s+'), ' '),
      phoneNumberOrEmail: contactController.text.trim(),
      password: passwordController.text,
      wilaya: selectedWilaya!,
      commune: _communeValue,
    );
  }

  Future<void> submit() async {
    if (isLoading) return;
    final RegisterModel? registration = buildRegistrationModel();
    if (registration == null) return;
    final RegistrationAction? action = register;
    if (action == null) {
      status = RegistrationSubmissionStatus.unavailable;
      statusMessage = 'Account creation is not connected yet. Your details have not been sent.';
      _notify();
      return;
    }

    status = RegistrationSubmissionStatus.loading;
    statusMessage = null;
    _notify();
    try {
      await action(registration);
      if (_isDisposed) return;
      status = RegistrationSubmissionStatus.success;
      statusMessage = 'Your account has been created.';
    } catch (_) {
      if (_isDisposed) return;
      status = RegistrationSubmissionStatus.error;
      statusMessage = 'We could not create your account. Please try again.';
    }
    _notify();
  }

  PasswordStrength? _calculatePasswordStrength(String value) {
    if (value.isEmpty) return null;
    int score = 0;
    if (value.length >= 8) score++;
    if (value.length >= 12) score++;
    if (RegExp(r'[a-z]').hasMatch(value)) score++;
    if (RegExp(r'[A-Z]').hasMatch(value)) score++;
    if (RegExp(r'\d').hasMatch(value)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    if (score <= 2) return PasswordStrength.weak;
    if (score <= 4) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    fullNameController
      ..removeListener(_handleFullNameEdit)
      ..dispose();
    contactController
      ..removeListener(_handleContactEdit)
      ..dispose();
    passwordController
      ..removeListener(_handlePasswordEdit)
      ..dispose();
    customCommuneController
      ..removeListener(_handleCustomCommuneEdit)
      ..dispose();
    super.dispose();
  }
}
