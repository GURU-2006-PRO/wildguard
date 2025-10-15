import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'location_update.freezed.dart';
part 'location_update.g.dart';

@freezed
class LocationUpdate with _$LocationUpdate {
  const factory LocationUpdate({
    String? id,
    required String userId,
    required double latitude,
    required double longitude,
    required DateTime timestamp,
    double? accuracy,
    double? altitude,
    double? speed,
    double? heading,
    String? deviceInfo,
    @Default(false) bool isEmergency,
  }) = _LocationUpdate;

  factory LocationUpdate.fromJson(Map<String, dynamic> json) =>
      _$LocationUpdateFromJson(json);
}

extension LocationUpdateExtensions on LocationUpdate {
  LatLng get latLng => LatLng(latitude, longitude);
}