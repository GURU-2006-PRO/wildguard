import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/alert_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../admin/data/alert_repository.dart';
import '../../../admin/presentation/providers/alert_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: alertsAsync.when(
        data: (alerts) => _buildNotificationsList(alerts),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildNotificationsList(List<AlertModel> alerts) {
    if (alerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: AppTextStyles.subtitle1,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return _NotificationTile(alert: alert);
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AlertModel alert;

  const _NotificationTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: _getSeverityColor(alert.severity).withOpacity(0.2),
        child: Icon(
          _getSeverityIcon(alert.severity),
          color: _getSeverityColor(alert.severity),
        ),
      ),
      title: Text(
        '${alert.species} Sighting',
        style: AppTextStyles.subtitle1,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          if (alert.description != null)
            Text(
              alert.description!,
              style: AppTextStyles.body2,
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 14,
                color: AppColors.grey600,
              ),
              const SizedBox(width: 4),
              Text(
                _getTimeAgo(alert.timestamp),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.grey600,
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.location_on,
                size: 14,
                color: AppColors.grey600,
              ),
              const SizedBox(width: 4),
              Text(
                '${alert.position.latitude.toStringAsFixed(4)}, ${alert.position.longitude.toStringAsFixed(4)}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () {
        // Navigate to alert details or map
      },
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'critical':
        return AppColors.severityCritical;
      case 'high':
        return AppColors.severityHigh;
      case 'medium':
        return AppColors.severityMedium;
      default:
        return AppColors.severityLow;
    }
  }

  IconData _getSeverityIcon(String severity) {
    switch (severity) {
      case 'critical':
        return Icons.warning;
      case 'high':
        return Icons.warning_amber;
      case 'medium':
        return Icons.info;
      default:
        return Icons.info_outline;
    }
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}