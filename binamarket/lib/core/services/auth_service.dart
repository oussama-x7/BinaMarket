import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthUser {
  final String uid;
  final String? displayName;
  final String? email;
  final String? phoneNumber;
  final String? photoUrl;

  const AuthUser({
    required this.uid,
    this.displayName,
    this.email,
    this.phoneNumber,
    this.photoUrl,
  });
}

enum AuthFailureCode {
  invalidEmail,
  weakPassword,
  emailAlreadyInUse,
  invalidCredential,
  wrongPassword,
  userNotFound,
  invalidPhoneNumber,
  invalidVerificationCode,
  tooManyRequests,
  networkError,
  cancelled,
  googleNotConfigured,
  requiresRecentLogin,
  credentialAlreadyInUse,
  unsupportedPlatform,
  unknown,
}

class AuthFailure implements Exception {
  final AuthFailureCode code;
  final String? debugMessage;

  const AuthFailure(this.code, {this.debugMessage});

  @override
  String toString() => 'AuthFailure($code: $debugMessage)';
}

abstract class AuthService {
  bool get isSupported;
  AuthUser? get currentUser;

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthUser> signInWithGoogle();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(AuthUser user) onAutoVerified,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  });

  Future<AuthUser> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  });

  Future<void> verifyPhoneNumberForUpdate({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function() onAutoUpdated,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  });

  Future<void> updatePhoneWithSmsCode({
    required String verificationId,
    required String smsCode,
  });

  Future<void> sendEmailUpdateVerification(String newEmail);

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  final bool Function() _isSupportedPlatform;
  final String _serverClientId;
  bool _googleInitialized = false;

  FirebaseAuthService({
    bool Function()? isSupportedPlatform,
    String? serverClientId,
  })  : _isSupportedPlatform =
            isSupportedPlatform ?? defaultIsSupportedPlatform,
        _serverClientId = (serverClientId ?? googleServerClientId).trim();

  static bool defaultIsSupportedPlatform() {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  @override
  bool get isSupported => _isSupportedPlatform();

  @override
  AuthUser? get currentUser {
    if (!isSupported) return null;
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user == null ? null : _mapUser(user);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _ensureSupported();
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _ensureSupported();
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      if (!user.emailVerified) {
        try {
          await user.sendEmailVerification();
        } catch (_) {}
      }
      final refreshed = FirebaseAuth.instance.currentUser ?? user;
      return _mapUser(refreshed);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    _ensureSupported();
    if (_serverClientId.isEmpty) {
      throw const AuthFailure(
        AuthFailureCode.googleNotConfigured,
        debugMessage: 'GOOGLE_SERVER_CLIENT_ID is empty',
      );
    }
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: _serverClientId,
        );
        _googleInitialized = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          AuthFailureCode.unknown,
          debugMessage: 'Missing Google ID token',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCred.user;
      if (user == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      return _mapUser(user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(AuthFailureCode.cancelled);
      }
      throw AuthFailure(
        AuthFailureCode.unknown,
        debugMessage: e.description ?? e.code.name,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(AuthUser user) onAutoVerified,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    _ensureSupported();
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: forceResendingToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final cred =
                await FirebaseAuth.instance.signInWithCredential(credential);
            final user = cred.user;
            if (user != null) {
              onAutoVerified(_mapUser(user));
            } else {
              onFailed(const AuthFailure(AuthFailureCode.unknown));
            }
          } on FirebaseAuthException catch (e) {
            onFailed(_mapFirebaseException(e));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onFailed(_mapFirebaseException(e));
        },
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: onTimeout,
      );
    } on FirebaseAuthException catch (e) {
      onFailed(_mapFirebaseException(e));
    }
  }

  @override
  Future<AuthUser> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    _ensureSupported();
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCred.user;
      if (user == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> verifyPhoneNumberForUpdate({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function() onAutoUpdated,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    _ensureSupported();
    final current = FirebaseAuth.instance.currentUser;
    if (current == null) {
      onFailed(const AuthFailure(AuthFailureCode.userNotFound));
      return;
    }
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          await current.updatePhoneNumber(credential);
          await current.reload();
          onAutoUpdated();
        } on FirebaseAuthException catch (e) {
          onFailed(_mapFirebaseException(e));
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        onFailed(_mapFirebaseException(e));
      },
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: onTimeout,
    );
  }

  @override
  Future<void> updatePhoneWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    _ensureSupported();
    final current = FirebaseAuth.instance.currentUser;
    if (current == null) {
      throw const AuthFailure(AuthFailureCode.userNotFound);
    }
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      await current.updatePhoneNumber(credential);
      await current.reload();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> sendEmailUpdateVerification(String newEmail) async {
    _ensureSupported();
    final current = FirebaseAuth.instance.currentUser;
    if (current == null) {
      throw const AuthFailure(AuthFailureCode.userNotFound);
    }
    try {
      await current.verifyBeforeUpdateEmail(newEmail.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!isSupported) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
  }

  void _ensureSupported() {
    if (!isSupported) {
      throw const AuthFailure(AuthFailureCode.unsupportedPlatform);
    }
  }

  static AuthUser _mapUser(User user) {
    return AuthUser(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      phoneNumber: user.phoneNumber,
      photoUrl: user.photoURL,
    );
  }

  static AuthFailure _mapFirebaseException(FirebaseAuthException e) {
    debugPrint('FirebaseAuthException [${e.code}]: ${e.message}');
    final code = switch (e.code) {
      'invalid-email' => AuthFailureCode.invalidEmail,
      'weak-password' => AuthFailureCode.weakPassword,
      'email-already-in-use' => AuthFailureCode.emailAlreadyInUse,
      'invalid-credential' => AuthFailureCode.invalidCredential,
      'wrong-password' => AuthFailureCode.wrongPassword,
      'user-not-found' => AuthFailureCode.userNotFound,
      'invalid-phone-number' => AuthFailureCode.invalidPhoneNumber,
      'invalid-verification-code' ||
      'session-expired' => AuthFailureCode.invalidVerificationCode,
      'too-many-requests' ||
      'quota-exceeded' => AuthFailureCode.tooManyRequests,
      'network-request-failed' => AuthFailureCode.networkError,
      'web-context-cancelled' => AuthFailureCode.cancelled,
      'requires-recent-login' => AuthFailureCode.requiresRecentLogin,
      'credential-already-in-use' => AuthFailureCode.credentialAlreadyInUse,
      _ => AuthFailureCode.unknown,
    };
    return AuthFailure(code, debugMessage: e.message ?? e.code);
  }
}
