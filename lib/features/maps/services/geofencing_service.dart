import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class GeofenceData {
  final String id;
  final List<LatLng> points;
  final String name;
  final String description;

  GeofenceData({
    required this.id,
    required this.points,
    this.name = '',
    this.description = '',
  });

  bool containsLocation(LatLng location) {
    if (points.length < 3) return false;

    bool isInside = false;
    final int vertexCount = points.length;

    for (int i = 0, j = vertexCount - 1; i < vertexCount; j = i++) {
      if (((points[i].latitude > location.latitude) !=
              (points[j].latitude > location.latitude)) &&
          (location.longitude <
              (points[j].longitude - points[i].longitude) *
                      (location.latitude - points[i].latitude) /
                      (points[j].latitude - points[i].latitude) +
                  points[i].longitude)) {
        isInside = !isInside;
      }
    }

    return isInside;
  }
}

final geofencingServiceProvider = Provider<GeofencingService>((ref) {
  return GeofencingService();
});

class GeofencingService {
  final List<GeofenceData> _geofences = [];

  List<GeofenceData> getGeofences() {
    return List.unmodifiable(_geofences);
  }

  void addGeofence({
    required String id,
    required List<LatLng> points,
    String name = '',
    String description = '',
  }) {
    _geofences.add(GeofenceData(
      id: id,
      points: points,
      name: name,
      description: description,
    ));
  }

  void removeGeofence(String id) {
    _geofences.removeWhere((geofence) => geofence.id == id);
  }

  void updateGeofence({
    required String id,
    List<LatLng>? points,
    String? name,
    String? description,
  }) {
    final index = _geofences.indexWhere((geofence) => geofence.id == id);
    if (index != -1) {
      final oldGeofence = _geofences[index];
      _geofences[index] = GeofenceData(
        id: id,
        points: points ?? oldGeofence.points,
        name: name ?? oldGeofence.name,
        description: description ?? oldGeofence.description,
      );
    }
  }

  bool isLocationInGeofence(LatLng location) {
    return _geofences.any((geofence) => geofence.containsLocation(location));
  }

  List<GeofenceData> getContainingGeofences(LatLng location) {
    return _geofences
        .where((geofence) => geofence.containsLocation(location))
        .toList();
  }
}