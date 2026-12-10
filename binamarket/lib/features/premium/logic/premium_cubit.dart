import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/repositories/premium_repository.dart';
import 'package:binamarket/features/premium/logic/premium_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

class PremiumCubit extends Cubit<PremiumState> {
  final PremiumRepository _premiumRepository;
  final ProfileRepository _profileRepository;

  PremiumCubit({
    required this._premiumRepository,
    required ProfileRepository profileRepository,
  }) : _profileRepository = profileRepository,
       super(const PremiumState());

  Future<void> loadPremium({int? userId, String? specialty}) async {
    emit(
      state.copyWith(
        status: PremiumStatus.loading,
        errorCode: PremiumErrorCode.none,
      ),
    );
    try {
      final resolvedUserId =
          userId ?? (await _profileRepository.getOrCreateDefaultUser()).id!;
      await _premiumRepository.seedProfessionalsIfEmpty();
      final pros = await _premiumRepository.getProfessionals(
        specialty: specialty,
      );
      final reqs = await _premiumRepository.getRequestsByUser(resolvedUserId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PremiumStatus.success,
          userId: resolvedUserId,
          professionals: pros,
          requests: reqs,
          selectedSpecialty: specialty,
          clearSelectedSpecialty: specialty == null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PremiumStatus.failure,
          errorCode: PremiumErrorCode.loadFailed,
        ),
      );
    }
  }

  Future<void> submitRequest({
    required int? professionalId,
    int? projectId,
    required String serviceName,
    required String message,
    double? price,
    String? attachmentPath,
  }) async {
    emit(
      state.copyWith(
        status: PremiumStatus.loading,
        errorCode: PremiumErrorCode.none,
        clearLastSubmittedRequestId: true,
      ),
    );
    try {
      final uid =
          state.userId ??
          (await _profileRepository.getOrCreateDefaultUser()).id!;
      final serviceType =
          PremiumRepository.serviceNameToDbType[serviceName] ?? 'consultation';

      final req = PremiumRequestModel(
        userId: uid,
        projectId: projectId,
        professionalId: professionalId,
        serviceType: serviceType,
        status: 'pending',
        message: message.trim(),
        price: price,
        attachmentPath: attachmentPath,
        createdAt: DateTime.now().toIso8601String(),
      );

      final id = await _premiumRepository.insert(req);
      if (id <= 0) {
        throw StateError('Insert premium request returned invalid id $id');
      }

      final reqs = await _premiumRepository.getRequestsByUser(uid);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PremiumStatus.success,
          userId: uid,
          requests: reqs,
          lastSubmittedRequestId: id,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PremiumStatus.failure,
          errorCode: PremiumErrorCode.submitFailed,
        ),
      );
    }
  }

  void clearLastSubmittedRequestId() {
    if (state.lastSubmittedRequestId == null) return;
    emit(state.copyWith(clearLastSubmittedRequestId: true));
  }
}
