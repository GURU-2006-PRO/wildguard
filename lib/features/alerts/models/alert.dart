import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'alert.freezed.dart';
part 'alert.g.dart';

enum AlertType {
  @JsonValue('danger')
  danger,
  @JsonValue('warning')
  warning,
  @JsonValue('info')
  info,
  @JsonValue('emergency')
  emergency
}

enum AlertStatus {
  @JsonValue('active')
  active,
  @JsonValue('acknowledged')
  acknowledged,
  @JsonValue('resolved')
  resolved,
  @JsonValue('expired')
  expired
}

@freezed
class Alert with _$Alert {
  const factory Alert({
    String? id,
    required String title,
    required String message,
    required AlertType type,
    required String senderId,
    required DateTime timestamp,
    required double latitude,
    required double longitude,
    double? radius,
    @Default(AlertStatus.active) AlertStatus status,
    DateTime? expiresAt,
    List<String>? targetUserIds,
    List<String>? targetRoles,
    Map<String, dynamic>? metadata,
  }) = _Alert;

  factory Alert.fromJson(Map<String, dynamic> json) =>
      _$AlertFromJson(json);
}

extension AlertExtensions on Alert {
  LatLng get location => LatLng(latitude, longitude);
  
  bool get isExpired => 
    expiresAt != null && DateTime.now().isAfter(expiresAt!);
    
  bool isRelevantFor(String userId, List<String> userRoles) {
    if (targetUserIds?.isEmpty ?? true && targetRoles?.isEmpty ?? true) {
      return true; // Alert for everyone
    }
    
    return (targetUserIds?.contains(userId) ?? false) ||
           userRoles.any((role) => targetRoles?.contains(role) ?? false);
  }
}