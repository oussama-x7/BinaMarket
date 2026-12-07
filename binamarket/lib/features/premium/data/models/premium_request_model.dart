import 'package:binamarket/core/database/db_constants.dart';

class PremiumRequestModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int userId;
  final int? projectId;
  final int? professionalId;
  final String? serviceType;
  final String status;
  final String? message;
  final double? price;
  final String? attachmentPath;
  final String createdAt;

  const PremiumRequestModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.userId,
    this.projectId,
    this.professionalId,
    this.serviceType,
    this.status = 'pending',
    this.message,
    this.price,
    this.attachmentPath,
    required this.createdAt,
  });

  factory PremiumRequestModel.fromMap(Map<String, dynamic> map) {
    return PremiumRequestModel(
      id: map[PremiumRequestCols.id] as int?,
      remoteId: map[PremiumRequestCols.remoteId] as String?,
      synced: (map[PremiumRequestCols.synced] as int? ?? 0) == 1,
      userId: map[PremiumRequestCols.userId] as int,
      projectId: map[PremiumRequestCols.projectId] as int?,
      professionalId: map[PremiumRequestCols.professionalId] as int?,
      serviceType: map[PremiumRequestCols.serviceType] as String?,
      status: map[PremiumRequestCols.status] as String? ?? 'pending',
      message: map[PremiumRequestCols.message] as String?,
      price: (map[PremiumRequestCols.price] as num?)?.toDouble(),
      attachmentPath: map[PremiumRequestCols.attachmentPath] as String?,
      createdAt: map[PremiumRequestCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) PremiumRequestCols.id: id,
      PremiumRequestCols.remoteId: remoteId,
      PremiumRequestCols.synced: synced ? 1 : 0,
      PremiumRequestCols.userId: userId,
      PremiumRequestCols.projectId: projectId,
      PremiumRequestCols.professionalId: professionalId,
      PremiumRequestCols.serviceType: serviceType,
      PremiumRequestCols.status: status,
      PremiumRequestCols.message: message,
      PremiumRequestCols.price: price,
      PremiumRequestCols.attachmentPath: attachmentPath,
      PremiumRequestCols.createdAt: createdAt,
    };
  }

  PremiumRequestModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? userId,
    int? projectId,
    int? professionalId,
    String? serviceType,
    String? status,
    String? message,
    double? price,
    String? attachmentPath,
    String? createdAt,
  }) {
    return PremiumRequestModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      professionalId: professionalId ?? this.professionalId,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      message: message ?? this.message,
      price: price ?? this.price,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
