import 'dart:math';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'location.dart';

part 'alert_model.freezed.dart';
part 'alert_model.g.dart';

@freezed
class AlertModel with _$AlertModel {
  const factory AlertModel({
    required String id,
    required String species,
    required double latitude,
    required double longitude,
    required String severity,
    required DateTime timestamp,
    String? cameraId,
    String? imageUrl,
    String? description,
    @Default(0.0) double confidence,
    @Default(false) bool verified,
    String? verifiedBy,
    @Default(0) int reportCount,
    @Default([]) List<String> reportedBy,
    @Default({}) Map<String, dynamic> metadata,
  }) = _AlertModel;

  factory AlertModel.fromJson(Map<String, dynamic> json) =>
      _$AlertModelFromJson(json);
}

extension AlertModelExtension on AlertModel {
  ll.LatLng get position => ll.LatLng(latitude, longitude);
  Location get location => Location(latitude: latitude, longitude: longitude);

  bool get isCritical => severity == 'critical';
  bool get isHigh => severity == 'high';
  bool get isMedium => severity == 'medium';
  bool get isLow => severity == 'low';

  String get severityLabel {
    switch (severity) {
      case 'critical':
        return 'Critical';
      case 'high':
        return 'High';
      case 'medium':
        return 'Medium';
      case 'low':
        return 'Low';
      default:
        return 'Unknown';
    }
  }

  bool isExpired(int expiryHours) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    return difference.inHours > expiryHours;
  }

  double distanceFrom(double lat, double lng) {
    // Haversine formula for distance calculation
    const double earthRadius = 6371000; // meters
    final double dLat = _toRadians(latitude - lat);
    final double dLng = _toRadians(longitude - lng);

    final double a = 
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat)) * cos(_toRadians(latitude)) *
        sin(dLng / 2) * sin(dLng / 2);

    final double c = 2 * asin(sqrt(a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) => degrees * 3.141592653589793 / 180.0;
}
