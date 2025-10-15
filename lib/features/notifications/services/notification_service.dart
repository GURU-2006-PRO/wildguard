import 'dart:convert';
import 'package:http/http.dart' as http;

class NotificationChannelRequest {
  final String userId;
  final String latLong;
  final String firebaseToken;
  final String role;

  NotificationChannelRequest({
    required this.userId,
    required this.latLong,
    required this.firebaseToken,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'lat_long': latLong,
    'firebase_token': firebaseToken,
    'role': role,
  };
}

class NotificationService {
  static const String _baseUrl = 'https://99bf4b8f3074.ngrok-free.app/';

  Future<void> sendAnimalDetectionAlert({
    required String cameraId,
    required String animalType,
    required String location,
    required List<String> nearbyResidentIds,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/animal-detection-alert'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'camera_id': cameraId,
          'animal_type': animalType,
          'location': location,
          'nearby_resident_ids': nearbyResidentIds,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to send animal detection alert: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending animal detection alert: $e');
      rethrow;
    }
  }

  Future<bool> registerNotificationChannel({
    required String userId,
    required String latLong,
    required String firebaseToken,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/notification-channel'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(NotificationChannelRequest(
          userId: userId,
          latLong: latLong,
          firebaseToken: firebaseToken,
          role: role,
        ).toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Failed to register notification channel: ${response.statusCode}');
      }
    } catch (e) {
      print('Error registering notification channel: $e');
      return false;
    }
  }
}