class AppConstants {
  AppConstants._();

  // App Information
  static const String appName = 'Tadoba Forest Guardian';
  static const String appTagline = 'Protecting Wildlife, Empowering Communities';
  static const String appVersion = '1.0.0';

  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';
  static const String roleFieldOfficer = 'field_officer';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String camerasCollection = 'cameras';
  static const String alertsCollection = 'alerts';
  static const String sosCollection = 'sos_requests';
  static const String notificationsCollection = 'notifications';
  static const String analyticsCollection = 'analytics';
  static const String reportsCollection = 'reports';

  // Hive Boxes
  static const String userBox = 'user_box';
  static const String cameraBox = 'camera_box';
  static const String alertBox = 'alert_box';
  static const String settingsBox = 'settings_box';

  // Map Configuration
  static const double defaultLatitude = 20.2333; // Tadoba National Park
  static const double defaultLongitude = 79.3333;
  static const double defaultZoom = 12.0;
  static const double cameraDetectionRadius = 500.0; // meters
  static const int maxCamerasPerCluster = 10;
  static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapUserAgent = 'com.tadoba.forestguardian';

  // Alert Configuration
  static const int alertExpiryHours = 24;
  static const int criticalAlertRadius = 1000; // meters
  static const int highAlertRadius = 2000;
  static const int mediumAlertRadius = 3000;

  // Wildlife Species
  static const List<String> wildlifeSpecies = [
    'Tiger',
    'Leopard',
    'Sloth Bear',
    'Wild Dog',
    'Gaur',
    'Sambar',
    'Spotted Deer',
    'Nilgai',
    'Wild Boar',
    'Crocodile',
    'Python',
    'Other',
  ];

  // Alert Severity Levels
  static const String severityLow = 'low';
  static const String severityMedium = 'medium';
  static const String severityHigh = 'high';
  static const String severityCritical = 'critical';

  // Camera Status
  static const String cameraActive = 'active';
  static const String cameraOffline = 'offline';
  static const String cameraMaintenance = 'maintenance';

  // SOS Status
  static const String sosPending = 'pending';
  static const String sosInProgress = 'in_progress';
  static const String sosResolved = 'resolved';
  static const String sosCancelled = 'cancelled';

  // Notification Types
  static const String notificationAlert = 'alert';
  static const String notificationSOS = 'sos';
  static const String notificationUpdate = 'update';
  static const String notificationWarning = 'warning';

  // Shared Preferences Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyLocationPermission = 'location_permission';

  // Languages
  static const String langEnglish = 'en';
  static const String langHindi = 'hi';
  static const String langMarathi = 'mr';

  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 2);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Configuration
  static const int maxImageSizeMB = 5;
  static const int imageQuality = 85;
  static const int thumbnailSize = 200;

  // AR Configuration
  static const double arDetectionRange = 100.0; // meters
  static const double arWarningDistance = 50.0; // meters
  static const double arDangerDistance = 20.0; // meters

  // Analytics
  static const int predictionHours = 12;
  static const int heatmapGridSize = 50;
  static const double riskThresholdLow = 0.3;
  static const double riskThresholdMedium = 0.6;
  static const double riskThresholdHigh = 0.8;

  // Performance
  static const int cacheExpiryDays = 7;
  static const int maxCachedImages = 100;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
}
