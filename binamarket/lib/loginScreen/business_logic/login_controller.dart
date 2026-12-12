import 'package:flutter/widgets.dart';

import 'auth_validator.dart';

enum LoginSubmissionStatus { idle, loading, success, error, unavailable }

typedef LoginAction = Future<void> Function(String identifier, String password);
typedef PasswordResetAction = Future<void> Function(String identifier);

/// Owns login form state and delegates authentication to an optional adapter.
class LoginController extends ChangeNotifier {
  LoginController({
    this.validator = const AuthValidator(),
    this.authenticate,
    this.sendPasswordReset,
  }) {
    identifierController.addListener(_handleIdentifierEdit);
    passwordController.addListener(_handlePasswordEdit);
  }

  final AuthValidator validator;
  final LoginAction? authenticate;
  final PasswordResetAction? sendPasswordReset;
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? identifierError;
  String? passwordError;
  String? statusMessage;
  bool isPasswordVisible = false;
  LoginSubmissionStatus status = LoginSubmissionStatus.idle;
  bool _isDisposed = false;

  bool get isLoading => status == LoginSubmissionStatus.loading;

  void _handleIdentifierEdit() {
    identifierError = null;
    _clearStatus();
    _notify();
  }

  void _handlePasswordEdit() {
    passwordError = null;
    _clearStatus();
    _notify();
  }

  void _clearStatus() {
    statusMessage = null;
    status = LoginSubmissionStatus.idle;
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    _notify();
  }

  bool validate() {
    identifierError = validator.validateEmailOrAlgerianPhone(
      identifierController.text,
    );
    passwordError = validator.validatePassword(passwordController.text);
    _clearStatus();
    _notify();
    return identifierError == null && passwordError == null;
  }

  Future<void> submit() async {
    if (isLoading || !validate()) return;
    final LoginAction? action = authenticate;
    if (action == null) {
      status = LoginSubmissionStatus.unavailable;
      statusMessage =
          'Sign in is not connected yet. Your details have not been sent.';
      _notify();
      return;
    }

    status = LoginSubmissionStatus.loading;
    statusMessage = null;
    _notify();
    try {
      await action(identifierController.text.trim(), passwordController.text);
      if (_isDisposed) return;
      status = LoginSubmissionStatus.success;
      statusMessage = 'You are signed in.';
    } catch (_) {
      if (_isDisposed) return;
      status = LoginSubmissionStatus.error;
      statusMessage = 'We could not sign you in. Please try again.';
    }
    _notify();
  }

  Future<void> requestPasswordReset() async {
    identifierError = validator.validateEmailOrAlgerianPhone(
      identifierController.text,
    );
    if (identifierError != null) {
      _clearStatus();
      _notify();
      return;
    }
    final PasswordResetAction? action = sendPasswordReset;
    if (action == null) {
      status = LoginSubmissionStatus.unavailable;
      statusMessage = 'Password recovery is not connected yet. Your details have not been sent.';
      _notify();
      return;
    }

    status = LoginSubmissionStatus.loading;
    statusMessage = null;
    _notify();
    try {
      await action(identifierController.text.trim());
      if (_isDisposed) return;
      status = LoginSubmissionStatus.success;
      statusMessage =
          'If an account matches, recovery instructions are on the way.';
    } catch (_) {
      if (_isDisposed) return;
      status = LoginSubmissionStatus.error;
      statusMessage = 'We could not start password recovery. Please try again.';
    }
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    identifierController
      ..removeListener(_handleIdentifierEdit)
      ..dispose();
    passwordController
      ..removeListener(_handlePasswordEdit)
      ..dispose();
    super.dispose();
  }
}
