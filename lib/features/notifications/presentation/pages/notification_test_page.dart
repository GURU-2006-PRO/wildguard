import 'package:flutter/material.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class NotificationTestPage extends StatelessWidget {
  const NotificationTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTestCard(
            title: 'Basic Notification',
            description: 'Test a simple notification with title and body',
            onTest: () {
              notificationService.showLocalNotification(
                id: 1,
                title: 'Test Notification',
                body: 'This is a test notification',
              );
            },
          ),
          const SizedBox(height: 16),
          _buildTestCard(
            title: 'Critical Alert',
            description: 'Test a critical alert with custom sound',
            onTest: () {
              notificationService.showCriticalAlert(
                title: 'Tiger Spotted!',
                body: 'A tiger has been spotted near your location. Please stay alert!',
              );
            },
          ),
          const SizedBox(height: 16),
          _buildTestCard(
            title: 'Scheduled Notification',
            description: 'Test a notification that triggers after 5 seconds',
            onTest: () {
              final scheduledTime = DateTime.now().add(const Duration(seconds: 5));
              notificationService.showLocalNotification(
                id: 2,
                title: 'Scheduled Test',
                body: 'This notification was scheduled 5 seconds ago',
              );
            },
          ),
          const SizedBox(height: 16),
          _buildTestCard(
            title: 'Cancel All Notifications',
            description: 'Cancel all pending notifications',
            onTest: () {
              notificationService.cancelAllNotifications();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications cancelled'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTestCard({
    required String title,
    required String description,
    required VoidCallback onTest,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTextStyles.h6),
            const SizedBox(height: 8),
            Text(
              description,
              style: AppTextStyles.body2.copyWith(color: AppColors.grey600),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onTest,
              child: const Text('Test'),
            ),
          ],
        ),
      ),
    );
  }
}