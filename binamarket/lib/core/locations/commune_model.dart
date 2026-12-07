import 'package:binamarket/core/database/db_constants.dart';

class CommuneModel {
  final int id;
  final int wilayaCode;
  final String name;
  final String? arName;
  final String? postCode;
  final double? latitude;
  final double? longitude;

  const CommuneModel({
    required this.id,
    required this.wilayaCode,
    required this.name,
    this.arName,
    this.postCode,
    this.latitude,
    this.longitude,
  });

  factory CommuneModel.fromMap(Map<String, dynamic> map) {
    return CommuneModel(
      id: map[CommuneCols.id] as int,
      wilayaCode: map[CommuneCols.wilayaCode] as int,
      name: map[CommuneCols.name] as String,
      arName: map[CommuneCols.arName] as String?,
      postCode: map[CommuneCols.postCode] as String?,
      latitude: (map[CommuneCols.latitude] as num?)?.toDouble(),
      longitude: (map[CommuneCols.longitude] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      CommuneCols.id: id,
      CommuneCols.wilayaCode: wilayaCode,
      CommuneCols.name: name,
      CommuneCols.arName: arName,
      CommuneCols.postCode: postCode,
      CommuneCols.latitude: latitude,
      CommuneCols.longitude: longitude,
    };
  }

  CommuneModel copyWith({
    int? id,
    int? wilayaCode,
    String? name,
    String? arName,
    String? postCode,
    double? latitude,
    double? longitude,
  }) {
    return CommuneModel(
      id: id ?? this.id,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      name: name ?? this.name,
      arName: arName ?? this.arName,
      postCode: postCode ?? this.postCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
