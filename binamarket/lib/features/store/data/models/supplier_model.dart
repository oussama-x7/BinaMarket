import 'package:binamarket/core/database/db_constants.dart';

class SupplierModel {
  final int? id;
  final String? remoteId;
  final String name;
  final int? wilayaCode;
  final String? phone;
  final double? rating;
  final String createdAt;

  const SupplierModel({
    this.id,
    this.remoteId,
    required this.name,
    this.wilayaCode,
    this.phone,
    this.rating,
    required this.createdAt,
  });

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map[SupplierCols.id] as int?,
      remoteId: map[SupplierCols.remoteId] as String?,
      name: map[SupplierCols.name] as String,
      wilayaCode: map[SupplierCols.wilayaCode] as int?,
      phone: map[SupplierCols.phone] as String?,
      rating: (map[SupplierCols.rating] as num?)?.toDouble(),
      createdAt: map[SupplierCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) SupplierCols.id: id,
      SupplierCols.remoteId: remoteId,
      SupplierCols.name: name,
      SupplierCols.wilayaCode: wilayaCode,
      SupplierCols.phone: phone,
      SupplierCols.rating: rating,
      SupplierCols.createdAt: createdAt,
    };
  }

  SupplierModel copyWith({
    int? id,
    String? remoteId,
    String? name,
    int? wilayaCode,
    String? phone,
    double? rating,
    String? createdAt,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      phone: phone ?? this.phone,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
