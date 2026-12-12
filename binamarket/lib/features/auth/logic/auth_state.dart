import 'package:equatable/equatable.dart';

import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';

enum AuthStatus {
  initial,
  loading,
  smsCodeSent,
  phoneUpdateSmsSent,
  phoneUpdated,
  emailVerificationSent,
  authenticated,
  failure,
  signedOut,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final AuthFailureCode? errorCode;
  final String? verificationId;
  final int? resendToken;
  final String? phoneNumber;
  final String? pendingName;
  final int? pendingWilayaCode;
  final String? pendingCommuneName;
  final String? pendingEmail;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorCode,
    this.verificationId,
    this.resendToken,
    this.phoneNumber,
    this.pendingName,
    this.pendingWilayaCode,
    this.pendingCommuneName,
    this.pendingEmail,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool clearUser = false,
    AuthFailureCode? errorCode,
    bool clearError = false,
    String? verificationId,
    bool clearVerificationId = false,
    int? resendToken,
    bool clearResendToken = false,
    String? phoneNumber,
    bool clearPhoneNumber = false,
    String? pendingName,
    int? pendingWilayaCode,
    String? pendingCommuneName,
    bool clearPendingProfile = false,
    String? pendingEmail,
    bool clearPendingEmail = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      verificationId: clearVerificationId
          ? null
          : (verificationId ?? this.verificationId),
      resendToken: clearResendToken ? null : (resendToken ?? this.resendToken),
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      pendingName:
          clearPendingProfile ? null : (pendingName ?? this.pendingName),
      pendingWilayaCode: clearPendingProfile
          ? null
          : (pendingWilayaCode ?? this.pendingWilayaCode),
      pendingCommuneName: clearPendingProfile
          ? null
          : (pendingCommuneName ?? this.pendingCommuneName),
      pendingEmail:
          clearPendingEmail ? null : (pendingEmail ?? this.pendingEmail),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user?.id,
        user?.remoteId,
        user?.name,
        user?.email,
        user?.phone,
        errorCode,
        verificationId,
        resendToken,
        phoneNumber,
        pendingName,
        pendingWilayaCode,
        pendingCommuneName,
        pendingEmail,
      ];
}
