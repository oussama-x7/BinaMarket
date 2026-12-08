import 'package:binamarket/core/database/db_constants.dart';

enum BuildingType {
  house(dbValue: 'house', label: 'House'),
  school(dbValue: 'school', label: 'School'),
  other(dbValue: 'other', label: 'Building');

  final String dbValue;
  final String label;

  const BuildingType({required this.dbValue, required this.label});

  static BuildingType fromDb(String? value) {
    for (final type in BuildingType.values) {
      if (type.dbValue == value) return type;
    }
    return BuildingType.other;
  }

  static BuildingType fromLabel(String? label) {
    for (final type in BuildingType.values) {
      if (type.label.toLowerCase() == label?.trim().toLowerCase()) {
        return type;
      }
    }
    return BuildingType.other;
  }
}

class ProjectModel {
  final int? id;
  final String? remoteId;
  final bool synced;
  final int userId;
  final String name;
  final String? buildingType;
  final double? landAreaM2;
  final double? totalBudget;
  final int? wilayaCode;
  final String status;
  final String createdAt;

  const ProjectModel({
    this.id,
    this.remoteId,
    this.synced = false,
    required this.userId,
    required this.name,
    this.buildingType,
    this.landAreaM2,
    this.totalBudget,
    this.wilayaCode,
    this.status = 'active',
    required this.createdAt,
  });

  BuildingType get buildingTypeEnum => BuildingType.fromDb(buildingType);

  String get wilayaBadge =>
      wilayaCode == null ? '-- W' : '${wilayaCode.toString().padLeft(2, '0')} W';

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map[ProjectCols.id] as int?,
      remoteId: map[ProjectCols.remoteId] as String?,
      synced: (map[ProjectCols.synced] as int? ?? 0) == 1,
      userId: map[ProjectCols.userId] as int,
      name: map[ProjectCols.name] as String,
      buildingType: map[ProjectCols.buildingType] as String?,
      landAreaM2: (map[ProjectCols.landAreaM2] as num?)?.toDouble(),
      totalBudget: (map[ProjectCols.totalBudget] as num?)?.toDouble(),
      wilayaCode: map[ProjectCols.wilayaCode] as int?,
      status: map[ProjectCols.status] as String? ?? 'active',
      createdAt: map[ProjectCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) ProjectCols.id: id,
      ProjectCols.remoteId: remoteId,
      ProjectCols.synced: synced ? 1 : 0,
      ProjectCols.userId: userId,
      ProjectCols.name: name,
      ProjectCols.buildingType: buildingType,
      ProjectCols.landAreaM2: landAreaM2,
      ProjectCols.totalBudget: totalBudget,
      ProjectCols.wilayaCode: wilayaCode,
      ProjectCols.status: status,
      ProjectCols.createdAt: createdAt,
    };
  }

  ProjectModel copyWith({
    int? id,
    String? remoteId,
    bool? synced,
    int? userId,
    String? name,
    String? buildingType,
    double? landAreaM2,
    double? totalBudget,
    int? wilayaCode,
    String? status,
    String? createdAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      synced: synced ?? this.synced,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      buildingType: buildingType ?? this.buildingType,
      landAreaM2: landAreaM2 ?? this.landAreaM2,
      totalBudget: totalBudget ?? this.totalBudget,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
