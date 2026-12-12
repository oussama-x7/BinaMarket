import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/core/services/sentry_service.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

class AuthRepository {
  final AuthService _authService;
  final ProfileRepository _profileRepository;
  final LocationsRepository _locationsRepository;

  AuthRepository({
    required AuthService authService,
    required ProfileRepository profileRepository,
    required LocationsRepository locationsRepository,
  }) : _authService = authService,
       _profileRepository = profileRepository,
       _locationsRepository = locationsRepository;

  bool get isSupported => _authService.isSupported;

  AuthUser? get currentUser => _authService.currentUser;

  /// Normalizes Algerian phone numbers to E.164 `+213XXXXXXXXX` format.
  /// Returns `null` if invalid.
  static String? normalizeDzPhone(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.isEmpty) return null;

    String normalized;
    if (cleaned.startsWith('+2130')) {
      normalized = '+213${cleaned.substring(5)}';
    } else if (cleaned.startsWith('002130')) {
      normalized = '+213${cleaned.substring(6)}';
    } else if (cleaned.startsWith('00213')) {
      normalized = '+213${cleaned.substring(5)}';
    } else if (cleaned.startsWith('2130')) {
      normalized = '+213${cleaned.substring(4)}';
    } else if (cleaned.startsWith('213')) {
      normalized = '+213${cleaned.substring(3)}';
    } else if (cleaned.startsWith('0')) {
      normalized = '+213${cleaned.substring(1)}';
    } else if (RegExp(r'^[567][0-9]{8}$').hasMatch(cleaned)) {
      normalized = '+213$cleaned';
    } else {
      normalized = cleaned;
    }

    if (!RegExp(r'^\+213[0-9]{9}$').hasMatch(normalized)) {
      return null;
    }
    return normalized;
  }

  Future<UserModel?> restoreSession() async {
    final user = _authService.currentUser;
    if (user == null) return null;
    return _persistAuthUser(user);
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    return _persistAuthUser(user, fallbackContact: email);
  }

  Future<UserModel> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    int? wilayaCode,
    String? communeName,
  }) async {
    final user = await _authService.signUpWithEmail(
      name: name,
      email: email,
      password: password,
    );
    return _persistAuthUser(
      user,
      fallbackName: name,
      fallbackContact: email,
      wilayaCode: wilayaCode,
      communeName: communeName,
    );
  }

  Future<UserModel> signInWithGoogle() async {
    final user = await _authService.signInWithGoogle();
    return _persistAuthUser(user);
  }

  Future<void> verifyPhoneNumber({
    required String rawPhone,
    int? forceResendingToken,
    String? fallbackName,
    int? wilayaCode,
    String? communeName,
    required void Function(UserModel user) onAutoVerified,
    required void Function(
      String verificationId,
      int? resendToken,
      String normalizedPhone,
    ) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    final normalized = normalizeDzPhone(rawPhone);
    if (normalized == null) {
      onFailed(const AuthFailure(AuthFailureCode.invalidPhoneNumber));
      return;
    }

    await _authService.verifyPhoneNumber(
      phoneNumber: normalized,
      forceResendingToken: forceResendingToken,
      onAutoVerified: (authUser) async {
        try {
          final localUser = await _persistAuthUser(
            authUser,
            fallbackName: fallbackName,
            fallbackContact: normalized,
            wilayaCode: wilayaCode,
            communeName: communeName,
          );
          onAutoVerified(localUser);
        } catch (e) {
          onFailed(
            e is AuthFailure
                ? e
                : AuthFailure(AuthFailureCode.unknown, debugMessage: '$e'),
          );
        }
      },
      onCodeSent: (verificationId, resendToken) =>
          onCodeSent(verificationId, resendToken, normalized),
      onFailed: onFailed,
      onTimeout: onTimeout,
    );
  }

  Future<UserModel> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
    String? fallbackName,
    int? wilayaCode,
    String? communeName,
  }) async {
    final authUser = await _authService.signInWithSmsCode(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _persistAuthUser(
      authUser,
      fallbackName: fallbackName,
      wilayaCode: wilayaCode,
      communeName: communeName,
    );
  }

  Future<void> verifyPhoneNumberForUpdate({
    required String rawPhone,
    int? forceResendingToken,
    required void Function() onAutoUpdated,
    required void Function(
      String verificationId,
      int? resendToken,
      String normalizedPhone,
    ) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    final normalized = normalizeDzPhone(rawPhone);
    if (normalized == null) {
      onFailed(const AuthFailure(AuthFailureCode.invalidPhoneNumber));
      return;
    }

    await _authService.verifyPhoneNumberForUpdate(
      phoneNumber: normalized,
      forceResendingToken: forceResendingToken,
      onAutoUpdated: onAutoUpdated,
      onCodeSent: (verificationId, resendToken) =>
          onCodeSent(verificationId, resendToken, normalized),
      onFailed: onFailed,
      onTimeout: onTimeout,
    );
  }

  Future<void> confirmPhoneUpdate({
    required String verificationId,
    required String smsCode,
  }) async {
    await _authService.updatePhoneWithSmsCode(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }

  Future<void> requestEmailUpdate(String newEmail) async {
    final trimmed = newEmail.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      throw const AuthFailure(AuthFailureCode.invalidEmail);
    }
    await _authService.sendEmailUpdateVerification(trimmed);
  }

  Future<UserModel> continueAsGuest({
    required String name,
    required String contact,
    int? wilayaCode,
    String? communeName,
  }) async {
    final communeId = await _resolveCommuneId(
      wilayaCode: wilayaCode,
      communeName: communeName,
    );
    return _profileRepository.upsertFromAuth(
      name: name,
      contact: contact,
      wilayaCode: wilayaCode,
      communeId: communeId,
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _profileRepository.clearActiveUser();
    SentryService.setUserId(null);
  }

  Future<UserModel> _persistAuthUser(
    AuthUser authUser, {
    String? fallbackName,
    String? fallbackContact,
    int? wilayaCode,
    String? communeName,
  }) async {
    final communeId = await _resolveCommuneId(
      wilayaCode: wilayaCode,
      communeName: communeName,
    );
    final contact =
        authUser.email ?? authUser.phoneNumber ?? fallbackContact ?? '';
    final name = (authUser.displayName != null &&
            authUser.displayName!.trim().isNotEmpty)
        ? authUser.displayName!.trim()
        : (fallbackName ?? '').trim();

    final user = await _profileRepository.upsertFromAuth(
      remoteId: authUser.uid,
      name: name,
      contact: contact,
      wilayaCode: wilayaCode,
      communeId: communeId,
      photoUrl: authUser.photoUrl,
    );
    SentryService.setUserId(authUser.uid);
    // TODO: Send Firebase ID token to Flask backend (firebase-admin verification).
    return user;
  }

  Future<int?> _resolveCommuneId({
    int? wilayaCode,
    String? communeName,
  }) async {
    if (wilayaCode == null ||
        communeName == null ||
        communeName.trim().isEmpty) {
      return null;
    }
    final matches = await _locationsRepository.searchCommunes(
      communeName,
      wilayaCode: wilayaCode,
    );
    return matches.isNotEmpty ? matches.first.id : null;
  }
}
