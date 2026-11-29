/// Centralized validation rules for BinaMarket authentication forms.
class AuthValidator {
  const AuthValidator();

  static final RegExp _emailPattern = RegExp(
    r"^[A-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$",
    caseSensitive: false,
  );
  static final RegExp _algerianPhonePattern = RegExp(
    r'^(?:0[567]\d{8}|\+213[567]\d{8}|00213[567]\d{8})$',
  );

  String? validateFullName(String value) {
    final String name = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return 'Enter your full name.';
    if (name.length < 3 || name.split(' ').length < 2) {
      return 'Enter at least your first and last name.';
    }
    if (RegExp(r'\d').hasMatch(name)) {
      return 'Your name cannot contain numbers.';
    }
    return null;
  }

  String? validateEmail(String value) {
    final String email = value.trim();
    if (email.isEmpty) return 'Enter your email address.';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  String? validateAlgerianPhone(String value) {
    final String phone = value.trim().replaceAll(RegExp(r'[\s().-]'), '');
    if (phone.isEmpty) return 'Enter your phone number.';
    if (!_algerianPhonePattern.hasMatch(phone)) {
      return 'Enter a valid Algerian phone number.';
    }
    return null;
  }

  String? validateEmailOrAlgerianPhone(String value) {
    final String input = value.trim();
    if (input.isEmpty) return 'Enter your email or phone number.';
    if (_emailPattern.hasMatch(input)) return null;
    return validateAlgerianPhone(input);
  }

  String? validatePassword(String value) {
    if (value.isEmpty) return 'Enter a password.';
    if (value.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  String? validateWilaya(String? value, Iterable<String> availableWilayas) {
    if (value == null || value.isEmpty) return 'Select your wilaya.';
    if (!availableWilayas.contains(value)) return 'Select a listed wilaya.';
    return null;
  }

  String? validateCommune(String? value) {
    if (value == null || value.trim().isEmpty) return 'Select your commune.';
    return null;
  }
}
