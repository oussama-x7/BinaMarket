import 'package:equatable/equatable.dart';

import 'package:binamarket/features/profile/data/models/profile_model.dart';

enum ProfileStatus { initial, loading, success, failure }

enum ProfileAction { none, loaded, signedIn, updated, loggedOut }

enum ProfileErrorCode { none, loadFailed, authFailed, updateFailed }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final ProfileAction action;
  final ProfileErrorCode errorCode;
  final UserModel? user;
  final String? communeName;
  final bool isLoggedIn;
  final bool notificationsEnabled;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.action = ProfileAction.none,
    this.errorCode = ProfileErrorCode.none,
    this.user,
    this.communeName,
    this.isLoggedIn = false,
    this.notificationsEnabled = true,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileAction? action,
    ProfileErrorCode? errorCode,
    UserModel? user,
    String? communeName,
    bool clearCommuneName = false,
    bool? isLoggedIn,
    bool? notificationsEnabled,
  }) {
    return ProfileState(
      status: status ?? this.status,
      action: action ?? this.action,
      errorCode: errorCode ?? this.errorCode,
      user: user ?? this.user,
      communeName: clearCommuneName ? null : (communeName ?? this.communeName),
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  List<Object?> get props => [
        status,
        action,
        errorCode,
        user?.id,
        user?.name,
        user?.email,
        user?.phone,
        user?.wilayaCode,
        user?.communeId,
        user?.address,
        user?.profileImagePath,
        communeName,
        isLoggedIn,
        notificationsEnabled,
      ];
}
