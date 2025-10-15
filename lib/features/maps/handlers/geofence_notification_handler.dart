import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/geofencing_service.dart';
import '../../notifications/services/notification_service.dart';

final geofenceNotificationHandlerProvider = Provider<GeofenceNotificationHandler>((ref) {
  return GeofenceNotificationHandler(
    geofencingService: ref.watch(geofencingServiceProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

class GeofenceNotificationHandler {
  final GeofencingService _geofencingService;
  final NotificationService _notificationService;

  GeofenceNotificationHandler({
    required GeofencingService geofencingService,
    required NotificationService notificationService,
  })  : _geofencingService = geofencingService,
        _notificationService = notificationService;

  void handleLocationUpdate(LatLng newLocation) {
    final containingGeofences = _geofencingService.getContainingGeofences(newLocation);
    
    if (containingGeofences.isNotEmpty) {
      for (final geofence in containingGeofences) {
        _notificationService.showNotification(
          title: 'Geofence Alert',
          body: 'You have entered ${geofence.name.isNotEmpty ? geofence.name : "a protected area"}',
          payload: 'geofence_${geofence.id}',
        );
      }
    }
  }
}