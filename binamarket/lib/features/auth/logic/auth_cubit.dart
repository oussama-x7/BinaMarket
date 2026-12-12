import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/features/auth/data/repositories/auth_repository.dart';
import 'package:binamarket/features/auth/logic/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState());

  bool get isFirebaseSupported => _authRepository.isSupported;

  bool get isFirebaseUserSignedIn =>
      _authRepository.isSupported && _authRepository.currentUser != null;

  Future<void> signInWithIdentifier({
    required String identifier,
    required String password,
  }) async {
    final trimmed = identifier.trim();
    if (!_authRepository.isSupported) {
      await continueAsGuest(
        name: 'Oussama Bouziane',
        contact: trimmed,
      );
      return;
    }

    if (trimmed.contains('@')) {
      emit(state.copyWith(status: AuthStatus.loading, clearError: true));
      try {
        final user = await _authRepository.signInWithEmail(
          email: trimmed,
          password: password,
        );
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            clearError: true,
            clearPendingProfile: true,
          ),
        );
      } on AuthFailure catch (e) {
        if (isClosed) return;
        emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
      } catch (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorCode: AuthFailureCode.unknown,
          ),
        );
      }
      return;
    }

    await _startPhoneVerification(rawPhone: trimmed);
  }

  Future<void> signUpWithIdentifier({
    required String name,
    required String identifier,
    required String password,
    int? wilayaCode,
    String? communeName,
  }) async {
    final trimmed = identifier.trim();
    if (!_authRepository.isSupported) {
      await continueAsGuest(
        name: name,
        contact: trimmed,
        wilayaCode: wilayaCode,
        communeName: communeName,
      );
      return;
    }

    if (trimmed.contains('@')) {
      emit(state.copyWith(status: AuthStatus.loading, clearError: true));
      try {
        final user = await _authRepository.signUpWithEmail(
          name: name,
          email: trimmed,
          password: password,
          wilayaCode: wilayaCode,
          communeName: communeName,
        );
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            clearError: true,
            clearPendingProfile: true,
          ),
        );
      } on AuthFailure catch (e) {
        if (isClosed) return;
        emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
      } catch (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorCode: AuthFailureCode.unknown,
          ),
        );
      }
      return;
    }

    await _startPhoneVerification(
      rawPhone: trimmed,
      fallbackName: name,
      wilayaCode: wilayaCode,
      communeName: communeName,
    );
  }

  Future<void> signInWithGoogle() async {
    if (!_authRepository.isSupported) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unsupportedPlatform,
        ),
      );
      return;
    }
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _authRepository.signInWithGoogle();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
          clearPendingProfile: true,
        ),
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> _startPhoneVerification({
    required String rawPhone,
    int? forceResendingToken,
    String? fallbackName,
    int? wilayaCode,
    String? communeName,
  }) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearError: true,
        pendingName: fallbackName,
        pendingWilayaCode: wilayaCode,
        pendingCommuneName: communeName,
      ),
    );
    try {
      await _authRepository.verifyPhoneNumber(
        rawPhone: rawPhone,
        forceResendingToken: forceResendingToken,
        fallbackName: fallbackName,
        wilayaCode: wilayaCode,
        communeName: communeName,
        onAutoVerified: (user) {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              clearError: true,
              clearVerificationId: true,
              clearResendToken: true,
              clearPhoneNumber: true,
              clearPendingProfile: true,
            ),
          );
        },
        onCodeSent: (verificationId, resendToken, normalizedPhone) {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.smsCodeSent,
              verificationId: verificationId,
              resendToken: resendToken,
              phoneNumber: normalizedPhone,
              clearError: true,
            ),
          );
        },
        onFailed: (failure) {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.failure,
              errorCode: failure.code,
            ),
          );
        },
        onTimeout: (verificationId) {
          if (isClosed) return;
          emit(state.copyWith(verificationId: verificationId));
        },
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> submitSmsCode(String smsCode) async {
    final verificationId = state.verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.invalidVerificationCode,
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _authRepository.signInWithSmsCode(
        verificationId: verificationId,
        smsCode: smsCode,
        fallbackName: state.pendingName,
        wilayaCode: state.pendingWilayaCode,
        communeName: state.pendingCommuneName,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
          clearVerificationId: true,
          clearResendToken: true,
          clearPhoneNumber: true,
          clearPendingProfile: true,
        ),
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> resendSmsCode() async {
    final phone = state.phoneNumber;
    if (phone == null || phone.isEmpty) return;
    await _startPhoneVerification(
      rawPhone: phone,
      forceResendingToken: state.resendToken,
      fallbackName: state.pendingName,
      wilayaCode: state.pendingWilayaCode,
      communeName: state.pendingCommuneName,
    );
  }

  Future<void> requestPhoneUpdate(
    String rawPhone, {
    int? forceResendingToken,
  }) async {
    if (!isFirebaseUserSignedIn) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unsupportedPlatform,
        ),
      );
      return;
    }
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      await _authRepository.verifyPhoneNumberForUpdate(
        rawPhone: rawPhone,
        forceResendingToken: forceResendingToken,
        onAutoUpdated: () {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.phoneUpdated,
              clearError: true,
              clearVerificationId: true,
              clearResendToken: true,
            ),
          );
        },
        onCodeSent: (verificationId, resendToken, normalizedPhone) {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.phoneUpdateSmsSent,
              verificationId: verificationId,
              resendToken: resendToken,
              phoneNumber: normalizedPhone,
              clearError: true,
            ),
          );
        },
        onFailed: (failure) {
          if (isClosed) return;
          emit(
            state.copyWith(
              status: AuthStatus.failure,
              errorCode: failure.code,
            ),
          );
        },
        onTimeout: (verificationId) {
          if (isClosed) return;
          emit(state.copyWith(verificationId: verificationId));
        },
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> confirmPhoneUpdateSmsCode(String smsCode) async {
    final verificationId = state.verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.invalidVerificationCode,
        ),
      );
      return;
    }
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      await _authRepository.confirmPhoneUpdate(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.phoneUpdated,
          clearError: true,
          clearVerificationId: true,
          clearResendToken: true,
        ),
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> resendPhoneUpdateSmsCode() async {
    final phone = state.phoneNumber;
    if (phone == null || phone.isEmpty) return;
    await requestPhoneUpdate(
      phone,
      forceResendingToken: state.resendToken,
    );
  }

  Future<void> requestEmailUpdate(String newEmail) async {
    if (!isFirebaseUserSignedIn) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unsupportedPlatform,
        ),
      );
      return;
    }
    final trimmed = newEmail.trim();
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        pendingEmail: trimmed,
        clearError: true,
      ),
    );
    try {
      await _authRepository.requestEmailUpdate(trimmed);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.emailVerificationSent,
          pendingEmail: trimmed,
          clearError: true,
        ),
      );
    } on AuthFailure catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: AuthStatus.failure, errorCode: e.code));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> continueAsGuest({
    required String name,
    required String contact,
    int? wilayaCode,
    String? communeName,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _authRepository.continueAsGuest(
        name: name,
        contact: contact,
        wilayaCode: wilayaCode,
        communeName: communeName,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: AuthFailureCode.unknown,
        ),
      );
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    if (isClosed) return;
    emit(
      state.copyWith(
        status: AuthStatus.signedOut,
        clearUser: true,
        clearError: true,
        clearVerificationId: true,
        clearResendToken: true,
        clearPhoneNumber: true,
        clearPendingProfile: true,
      ),
    );
  }

  void clearError() {
    if (state.errorCode == null && state.status != AuthStatus.failure) return;
    emit(state.copyWith(status: AuthStatus.initial, clearError: true));
  }
}
