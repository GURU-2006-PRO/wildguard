import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'incident.freezed.dart';
part 'incident.g.dart';

enum IncidentType {
  @JsonValue('wildlife_sighting')
  wildlifeSighting,
  @JsonValue('human_wildlife_conflict')
  humanWildlifeConflict,
  @JsonValue('poaching_activity')
  poachingActivity,
  @JsonValue('forest_fire')
  forestFire,
  @JsonValue('illegal_activity')
  illegalActivity,
  @JsonValue('other')
  other
}

enum IncidentStatus {
  @JsonValue('reported')
  reported,
  @JsonValue('investigating')
  investigating,
  @JsonValue('resolved')
  resolved,
  @JsonValue('closed')
  closed
}

@freezed
class Incident with _$Incident {
  const factory Incident({
    String? id,
    required String userId,
    required IncidentType type,
    required double latitude,
    required double longitude,
    required String description,
    required DateTime timestamp,
    @Default([]) List<String> mediaUrls,
    String? animalSpecies,
    int? estimatedCount,
    @Default(IncidentStatus.reported) IncidentStatus status,
    String? assignedTo,
    String? resolution,
    DateTime? resolvedAt,
    Map<String, dynamic>? additionalData,
  }) = _Incident;

  factory Incident.fromJson(Map<String, dynamic> json) =>
      _$IncidentFromJson(json);
}

extension IncidentExtensions on Incident {
  LatLng get location => LatLng(latitude, longitude);
}