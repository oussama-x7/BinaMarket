import 'package:equatable/equatable.dart';

import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';

enum PremiumStatus { initial, loading, success, failure }

enum PremiumErrorCode { none, loadFailed, submitFailed }

class PremiumState extends Equatable {
  final PremiumStatus status;
  final PremiumErrorCode errorCode;
  final int? userId;
  final List<ProfessionalModel> professionals;
  final List<PremiumRequestModel> requests;
  final String? selectedSpecialty;
  final int? lastSubmittedRequestId;

  const PremiumState({
    this.status = PremiumStatus.initial,
    this.errorCode = PremiumErrorCode.none,
    this.userId,
    this.professionals = const [],
    this.requests = const [],
    this.selectedSpecialty,
    this.lastSubmittedRequestId,
  });

  PremiumState copyWith({
    PremiumStatus? status,
    PremiumErrorCode? errorCode,
    int? userId,
    List<ProfessionalModel>? professionals,
    List<PremiumRequestModel>? requests,
    String? selectedSpecialty,
    bool clearSelectedSpecialty = false,
    int? lastSubmittedRequestId,
    bool clearLastSubmittedRequestId = false,
  }) {
    return PremiumState(
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      userId: userId ?? this.userId,
      professionals: professionals ?? this.professionals,
      requests: requests ?? this.requests,
      selectedSpecialty: clearSelectedSpecialty
          ? null
          : (selectedSpecialty ?? this.selectedSpecialty),
      lastSubmittedRequestId: clearLastSubmittedRequestId
          ? null
          : (lastSubmittedRequestId ?? this.lastSubmittedRequestId),
    );
  }

  @override
  List<Object?> get props => [
        status,
        errorCode,
        userId,
        professionals.map((p) => p.id).toList(),
        requests.map((r) => '${r.id}:${r.status}').toList(),
        selectedSpecialty,
        lastSubmittedRequestId,
      ];
}
