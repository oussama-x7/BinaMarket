import 'package:binamarket/core/database/db_constants.dart';

class ProfessionalModel {
  final int? id;
  final String? remoteId;
  final String name;
  final String specialty;
  final int? wilayaCode;
  final String? bio;
  final double? rating;
  final String? photoUrl;
  final String createdAt;

  const ProfessionalModel({
    this.id,
    this.remoteId,
    required this.name,
    required this.specialty,
    this.wilayaCode,
    this.bio,
    this.rating,
    this.photoUrl,
    required this.createdAt,
  });

  factory ProfessionalModel.fromMap(Map<String, dynamic> map) {
    return ProfessionalModel(
      id: map[ProfessionalCols.id] as int?,
      remoteId: map[ProfessionalCols.remoteId] as String?,
      name: map[ProfessionalCols.name] as String,
      specialty: map[ProfessionalCols.specialty] as String,
      wilayaCode: map[ProfessionalCols.wilayaCode] as int?,
      bio: map[ProfessionalCols.bio] as String?,
      rating: (map[ProfessionalCols.rating] as num?)?.toDouble(),
      photoUrl: map[ProfessionalCols.photoUrl] as String?,
      createdAt: map[ProfessionalCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) ProfessionalCols.id: id,
      ProfessionalCols.remoteId: remoteId,
      ProfessionalCols.name: name,
      ProfessionalCols.specialty: specialty,
      ProfessionalCols.wilayaCode: wilayaCode,
      ProfessionalCols.bio: bio,
      ProfessionalCols.rating: rating,
      ProfessionalCols.photoUrl: photoUrl,
      ProfessionalCols.createdAt: createdAt,
    };
  }

  ProfessionalModel copyWith({
    int? id,
    String? remoteId,
    String? name,
    String? specialty,
    int? wilayaCode,
    String? bio,
    double? rating,
    String? photoUrl,
    String? createdAt,
  }) {
    return ProfessionalModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      bio: bio ?? this.bio,
      rating: rating ?? this.rating,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
