import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../utils/logger.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    try {
      // Request permission for iOS
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      // Initialize local notifications
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Get FCM token
      final token = await _firebaseMessaging.getToken();
      AppLogger.info('FCM Token: $token');

      // Listen to foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Listen to background messages
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

      AppLogger.info('Notification service initialized');
    } catch (e, stackTrace) {
      AppLogger.error('Error initializing notifications', e, stackTrace);
    }
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationPriority priority = NotificationPriority.high,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'tadoba_alerts',
        'Wildlife Alerts',
        channelDescription: 'Notifications for wildlife sightings and alerts',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(id, title, body, details, payload: payload);
      AppLogger.info('Local notification shown: $title');
    } catch (e, stackTrace) {
      AppLogger.error('Error showing local notification', e, stackTrace);
    }
  }

  Future<void> showCriticalAlert({
    required String title,
    required String body,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'tadoba_critical',
      'Critical Alerts',
      channelDescription: 'Critical emergency notifications',
      importance: Importance.max,
      priority: Priority.max,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('alert_sound'),
      color: Color(0xFFC62828),
      ledColor: Color(0xFFC62828),
      ledOnMs: 1000,
      ledOffMs: 500,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'alert_sound.aiff',
      interruptionLevel: InterruptionLevel.critical,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    AppLogger.info('Foreground message: ${message.notification?.title}');
    
    if (message.notification != null) {
      showLocalNotification(
        id: message.hashCode,
        title: message.notification!.title ?? 'Notification',
        body: message.notification!.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  void _handleBackgroundMessage(RemoteMessage message) {
    AppLogger.info('Background message opened: ${message.notification?.title}');
    // Handle navigation based on message data
  }

  void _onNotificationTapped(NotificationResponse response) {
    AppLogger.info('Notification tapped: ${response.payload}');
    // Handle navigation based on payload
  }

  Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }

  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    AppLogger.info('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    AppLogger.info('Unsubscribed from topic: $topic');
  }

  Future<void> registerNotificationChannel({
    required String userId,
    required String latLong,
    required String firebaseToken,
    required String role,
  }) async {
    try {
      // Subscribe to topic based on role
      await _firebaseMessaging.subscribeToTopic(role);

      // Subscribe to geographic area topic
      final areaCode = _getAreaCode(latLong);
      await _firebaseMessaging.subscribeToTopic('area_$areaCode');

      // Subscribe to user-specific topic
      await _firebaseMessaging.subscribeToTopic('user_$userId');

      AppLogger.info('Registered notification channels for user: $userId');
    } catch (e, stackTrace) {
      AppLogger.error('Error registering notification channels', e, stackTrace);
    }
  }

  String _getAreaCode(String latLong) {
    try {
      final coordinates = latLong.split(',');
      final lat = double.parse(coordinates[0]);
      final long = double.parse(coordinates[1]);
      
      // Create a grid code based on latitude and longitude
      // This is a simple implementation - you might want to use a more sophisticated
      // geohashing algorithm in production
      final latGrid = (lat * 10).floor();
      final longGrid = (long * 10).floor();
      
      return '${latGrid}_$longGrid';
    } catch (e) {
      AppLogger.error('Error generating area code', e);
      return 'default';
    }
  }
}

enum NotificationPriority {
  low,
  medium,
  high,
  critical,
}
