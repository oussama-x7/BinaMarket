import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/profile/logic/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _profileRepository;
  final LocationsRepository _locationsRepository;

  ProfileCubit({
    required this._profileRepository,
    required LocationsRepository locationsRepository,
  }) : _locationsRepository = locationsRepository,
       super(const ProfileState());

  Future<void> init() async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        action: ProfileAction.none,
        errorCode: ProfileErrorCode.none,
      ),
    );
    try {
      final user = await _profileRepository.getOrCreateDefaultUser();
      final communeName = await _resolveCommuneName(
        wilayaCode: user.wilayaCode,
        communeId: user.communeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.loaded,
          user: user,
          communeName: communeName,
          clearCommuneName: communeName == null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorCode: ProfileErrorCode.loadFailed,
        ),
      );
    }
  }

  Future<void> signInOrRegister({
    required String name,
    required String contact,
    int? wilayaCode,
    String? communeName,
  }) async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        action: ProfileAction.none,
        errorCode: ProfileErrorCode.none,
      ),
    );
    try {
      int? communeId;
      if (wilayaCode != null && communeName != null && communeName.isNotEmpty) {
        final matches = await _locationsRepository.searchCommunes(
          communeName,
          wilayaCode: wilayaCode,
        );
        if (matches.isNotEmpty) {
          communeId = matches.first.id;
        }
      }
      final user = await _profileRepository.upsertFromAuth(
        name: name,
        contact: contact,
        wilayaCode: wilayaCode,
        communeId: communeId,
      );
      final resolvedCommune =
          communeName ??
          await _resolveCommuneName(
            wilayaCode: user.wilayaCode,
            communeId: user.communeId,
          );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.signedIn,
          user: user,
          communeName: resolvedCommune,
          clearCommuneName: resolvedCommune == null,
          isLoggedIn: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorCode: ProfileErrorCode.authFailed,
        ),
      );
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    int? wilayaCode,
    String? communeName,
    String? address,
    String? profileImagePath,
  }) async {
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        action: ProfileAction.none,
        errorCode: ProfileErrorCode.none,
      ),
    );
    try {
      final current =
          state.user ?? await _profileRepository.getOrCreateDefaultUser();
      int? communeId = current.communeId;
      if (wilayaCode != null && communeName != null && communeName.isNotEmpty) {
        final matches = await _locationsRepository.searchCommunes(
          communeName,
          wilayaCode: wilayaCode,
        );
        if (matches.isNotEmpty) {
          communeId = matches.first.id;
        }
      }

      final updatedModel = current.copyWith(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        wilayaCode: wilayaCode ?? current.wilayaCode,
        communeId: communeId,
        address: address?.trim() ?? current.address,
        profileImagePath: profileImagePath ?? current.profileImagePath,
      );
      final affected = await _profileRepository.update(updatedModel);
      if (affected == 0) {
        throw StateError('User ${current.id} not updated');
      }
      final reloaded =
          (await _profileRepository.getById(current.id!)) ?? updatedModel;
      final resolvedCommune =
          communeName ??
          await _resolveCommuneName(
            wilayaCode: reloaded.wilayaCode,
            communeId: reloaded.communeId,
          );

      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          action: ProfileAction.updated,
          user: reloaded,
          communeName: resolvedCommune,
          clearCommuneName: resolvedCommune == null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorCode: ProfileErrorCode.updateFailed,
        ),
      );
    }
  }

  void toggleNotifications(bool enabled) {
    emit(state.copyWith(notificationsEnabled: enabled));
  }

  void logout() {
    emit(state.copyWith(isLoggedIn: false, action: ProfileAction.loggedOut));
  }

  Future<String?> _resolveCommuneName({
    required int? wilayaCode,
    required int? communeId,
  }) async {
    if (wilayaCode == null || communeId == null) return null;
    final communes = await _locationsRepository.getCommunesByWilaya(wilayaCode);
    for (final c in communes) {
      if (c.id == communeId) return c.name;
    }
    return null;
  }
}
