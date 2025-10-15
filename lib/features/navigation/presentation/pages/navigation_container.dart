import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../admin/presentation/pages/admin_dashboard_page.dart';
import '../../../maps/presentation/pages/tadoba_map_page.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../analytics/presentation/pages/analytics_page.dart';
import '../../../assistant/presentation/pages/assistant_page.dart';

class NavigationContainer extends ConsumerWidget {
  const NavigationContainer({super.key});

  final _adminPages = const [
    AdminDashboardPage(), // Camera Map View
    AlertsPage(),         // Alert Monitoring
    AnalyticsPage(),      // Analytics
    AssistantPage(),      // AI Assistant with SOS
  ];

  final _userPages = const [
    TadobaMapPage(),      // Map View
    AlertsPage(),         // Alerts
    AssistantPage(),      // AI Assistant with SOS
  ];

  List<NavigationDestination> _getNavigationDestinations(bool isAdmin) {
    if (isAdmin) {
      return const [
        NavigationDestination(
          icon: Icon(Icons.camera_alt_outlined),
          selectedIcon: Icon(Icons.camera_alt),
          label: 'Cameras',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_outlined),
          selectedIcon: Icon(Icons.notifications),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.analytics_outlined),
          selectedIcon: Icon(Icons.analytics),
          label: 'Analytics',
        ),
        NavigationDestination(
          icon: Icon(Icons.support_agent_outlined),
          selectedIcon: Icon(Icons.support_agent),
          label: 'Assistant',
        ),
      ];
    } else {
      return const [
        NavigationDestination(
          icon: Icon(Icons.map_outlined),
          selectedIcon: Icon(Icons.map),
          label: 'Map',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_outlined),
          selectedIcon: Icon(Icons.notifications),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.support_agent_outlined),
          selectedIcon: Icon(Icons.support_agent),
          label: 'Assistant',
        ),
      ];
    }
  }

  static final selectedIndexProvider = StateProvider<int>((ref) => 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final selectedIndex = ref.watch(selectedIndexProvider);

    return currentUserAsync.when(
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isAdmin = user.role == AppConstants.roleAdmin || 
                       user.role == AppConstants.roleFieldOfficer;
        final pages = isAdmin ? _adminPages : _userPages;
        final destinations = _getNavigationDestinations(isAdmin);

        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              ref.read(selectedIndexProvider.notifier).state = index;
            },
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text(
            'Error: $error',
            style: AppTextStyles.body1.copyWith(color: AppColors.error),
          ),
        ),
      ),
    );
  }
}