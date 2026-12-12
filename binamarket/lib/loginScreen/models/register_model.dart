/// Data collected by the BinaMarket registration form.
///
/// Authentication is intentionally left to an injected integration callback;
/// this model is kept in memory and does not serialize credentials.
class RegisterModel {
  const RegisterModel({
    required this.fullName,
    required this.phoneNumberOrEmail,
    required this.password,
    required this.wilaya,
    required this.commune,
  });

  final String fullName;
  final String phoneNumberOrEmail;
  final String password;
  final String wilaya;
  final String commune;
}
