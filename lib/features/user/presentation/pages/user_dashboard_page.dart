import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/user_alert_map.dart';
import '../widgets/risk_prediction_view.dart';
import '../widgets/ar_shield_view.dart';
import '../widgets/sos_button_widget.dart';
import '../../../notifications/presentation/pages/notifications_screen.dart';
import '../../../notifications/presentation/pages/notification_test_page.dart';
import '../../../maps/presentation/pages/geofence_map_page.dart';

class UserDashboardPage extends ConsumerStatefulWidget {
  const UserDashboardPage({super.key});

  @override
  ConsumerState<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends ConsumerState<UserDashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    UserAlertMap(),
    RiskPredictionView(),
    ARShieldView(),
    GeofenceMapPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tadoba Guardian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'logout':
                  ref.read(authControllerProvider.notifier).signOut();
                  Navigator.of(context).pushReplacementNamed('/');
                  break;
                case 'test_notifications':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationTestPage(),
                    ),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline),
                    SizedBox(width: 12),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined),
                    SizedBox(width: 12),
                    Text('Settings'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'test_notifications',
                child: Row(
                  children: [
                    Icon(Icons.notifications, color: AppColors.forestGreen),
                    SizedBox(width: 12),
                    Text('Test Notifications'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.error),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          _pages[_selectedIndex],
          const Positioned(
            bottom: 100,
            right: 16,
            child: SOSButtonWidget(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppColors.forestGreen),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics, color: AppColors.wildlifeOrange),
            label: 'Risk',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_in_ar_outlined),
            selectedIcon: Icon(Icons.view_in_ar, color: AppColors.skyBlue),
            label: 'AR Shield',
          ),
        ],
      ),
    );
  }
}
