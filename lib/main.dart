import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'core/utils/logger.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/signup_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/notifications/services/notification_handler.dart';
import 'features/admin/presentation/pages/admin_dashboard_page.dart';
import 'features/user/presentation/pages/user_dashboard_page.dart';
import 'features/maps/presentation/pages/geofence_map_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase with error handling for development
    try {
      await Firebase.initializeApp();
      await NotificationHandler.instance.initialize();
      AppLogger.info('Firebase and notifications initialized');
    } catch (firebaseError) {
      AppLogger.warning('Firebase initialization failed (using development mode)', firebaseError);
      // Continue without Firebase for development
    }

    // Initialize Hive
    await Hive.initFlutter();
    AppLogger.info('Hive initialized');

    // Initialize Notification Service
    try {
      await NotificationService().initialize();
      AppLogger.info('Notification service initialized');
    } catch (notificationError) {
      AppLogger.warning('Notification service initialization failed', notificationError);
      // Continue without notifications for development
    }

    runApp(const ProviderScope(child: TadobaForestGuardianApp()));
  } catch (e, stackTrace) {
    AppLogger.fatal('App initialization failed', e, stackTrace);
    runApp(const ErrorApp());
  }
}

class TadobaForestGuardianApp extends StatelessWidget {
  const TadobaForestGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tadoba Forest Guardian',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/signup': (context) => const SignUpPage(),
        '/home': (context) => const HomePage(),
        '/admin-dashboard': (context) => const AdminDashboardPage(),
        '/user-dashboard': (context) => const UserDashboardPage(),
        '/geofence-map': (context) => const GeofenceMapPage(),
      },
    );
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Failed to initialize app',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Please restart the application'),
            ],
          ),
        ),
      ),
    );
  }
}
