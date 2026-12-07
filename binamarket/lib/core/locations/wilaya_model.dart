import 'package:binamarket/core/database/db_constants.dart';

class WilayaModel {
  final int code;
  final String name;
  final String region;
  final double lat;
  final double lng;
  final bool deliveryAvailable;
  final double deliveryFee;
  final String? remoteId;

  const WilayaModel({
    required this.code,
    required this.name,
    required this.region,
    required this.lat,
    required this.lng,
    this.deliveryAvailable = true,
    this.deliveryFee = 0.0,
    this.remoteId,
  });

  factory WilayaModel.fromMap(Map<String, dynamic> map) {
    return WilayaModel(
      code: map[WilayaCols.code] as int,
      name: map[WilayaCols.name] as String,
      region: map[WilayaCols.region] as String,
      lat: (map[WilayaCols.lat] as num).toDouble(),
      lng: (map[WilayaCols.lng] as num).toDouble(),
      deliveryAvailable: (map[WilayaCols.deliveryAvailable] as int) == 1,
      deliveryFee: (map[WilayaCols.deliveryFee] as num).toDouble(),
      remoteId: map[WilayaCols.remoteId] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      WilayaCols.code: code,
      WilayaCols.name: name,
      WilayaCols.region: region,
      WilayaCols.lat: lat,
      WilayaCols.lng: lng,
      WilayaCols.deliveryAvailable: deliveryAvailable ? 1 : 0,
      WilayaCols.deliveryFee: deliveryFee,
      WilayaCols.remoteId: remoteId,
    };
  }

  WilayaModel copyWith({
    int? code,
    String? name,
    String? region,
    double? lat,
    double? lng,
    bool? deliveryAvailable,
    double? deliveryFee,
    String? remoteId,
  }) {
    return WilayaModel(
      code: code ?? this.code,
      name: name ?? this.name,
      region: region ?? this.region,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      remoteId: remoteId ?? this.remoteId,
    );
  }
}
