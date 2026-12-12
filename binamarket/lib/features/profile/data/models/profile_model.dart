import 'package:binamarket/core/database/db_constants.dart';

class UserModel {
  final int? id;
  final String? remoteId;
  final String name;
  final String? email;
  final String? phone;
  final int? wilayaCode;
  final int? communeId;
  final String? address;
  final String? profileImagePath;
  final String createdAt;

  const UserModel({
    this.id,
    this.remoteId,
    required this.name,
    this.email,
    this.phone,
    this.wilayaCode,
    this.communeId,
    this.address,
    this.profileImagePath,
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
      communeId: map[UserCols.communeId] as int?,
      address: map[UserCols.address] as String?,
      profileImagePath: map[UserCols.profileImagePath] as String?,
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
      UserCols.communeId: communeId,
      UserCols.address: address,
      UserCols.profileImagePath: profileImagePath,
      UserCols.createdAt: createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? remoteId,
    String? name,
    String? email,
    bool clearEmail = false,
    String? phone,
    bool clearPhone = false,
    int? wilayaCode,
    bool clearWilayaCode = false,
    int? communeId,
    bool clearCommuneId = false,
    String? address,
    String? profileImagePath,
    bool clearProfileImagePath = false,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      email: clearEmail ? null : (email ?? this.email),
      phone: clearPhone ? null : (phone ?? this.phone),
      wilayaCode: clearWilayaCode ? null : (wilayaCode ?? this.wilayaCode),
      communeId: clearCommuneId ? null : (communeId ?? this.communeId),
      address: address ?? this.address,
      profileImagePath: clearProfileImagePath
          ? null
          : (profileImagePath ?? this.profileImagePath),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
