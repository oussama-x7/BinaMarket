import 'package:binamarket/core/database/db_constants.dart';

class UserModel {
  final int? id;
  final String? remoteId;
  final String name;
  final String? email;
  final String? phone;
  final int? wilayaCode;
  final String createdAt;

  const UserModel({
    this.id,
    this.remoteId,
    required this.name,
    this.email,
    this.phone,
    this.wilayaCode,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map[UserCols.id] as int?,
      remoteId: map[UserCols.remoteId] as String?,
      name: map[UserCols.name] as String,
      email: map[UserCols.email] as String?,
      phone: map[UserCols.phone] as String?,
      wilayaCode: map[UserCols.wilayaCode] as int?,
      createdAt: map[UserCols.createdAt] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) UserCols.id: id,
      UserCols.remoteId: remoteId,
      UserCols.name: name,
      UserCols.email: email,
      UserCols.phone: phone,
      UserCols.wilayaCode: wilayaCode,
      UserCols.createdAt: createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? remoteId,
    String? name,
    String? email,
    String? phone,
    int? wilayaCode,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      wilayaCode: wilayaCode ?? this.wilayaCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
