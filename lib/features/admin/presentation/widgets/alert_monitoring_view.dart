import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/models/alert_model.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/alert_repository.dart';
import '../providers/alert_provider.dart';

class AlertMonitoringView extends ConsumerStatefulWidget {
  const AlertMonitoringView({super.key});

  @override
  ConsumerState<AlertMonitoringView> createState() => _AlertMonitoringViewState();
}

class _AlertMonitoringViewState extends ConsumerState<AlertMonitoringView> {
  String? _selectedSpecies;
  String? _selectedSeverity;

  @override
  Widget build(BuildContext context) {
    final alertsAsync = ref.watch(alertsStreamProvider);

    return Column(
      children: [
        // Filters
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.grey50,
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedSpecies,
                  decoration: const InputDecoration(
                    labelText: 'Species',
                    prefixIcon: Icon(Icons.pets),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Species')),
                    ...AppConstants.wildlifeSpecies.map(
                      (species) => DropdownMenuItem(
                        value: species,
                        child: Text(species),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSpecies = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedSeverity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    prefixIcon: Icon(Icons.warning_amber),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All Levels')),
                    DropdownMenuItem(
                      value: AppConstants.severityCritical,
                      child: Text('Critical'),
                    ),
                    DropdownMenuItem(
                      value: AppConstants.severityHigh,
                      child: Text('High'),
                    ),
                    DropdownMenuItem(
                      value: AppConstants.severityMedium,
                      child: Text('Medium'),
                    ),
                    DropdownMenuItem(
                      value: AppConstants.severityLow,
                      child: Text('Low'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSeverity = value;
                    });
                  },
                ),
              ),
            ],
          ),
        ),

        // Alerts List
        Expanded(
          child: alertsAsync.when(
            data: (alerts) {
              final filteredAlerts = _filterAlerts(alerts);
              
              if (filteredAlerts.isEmpty) {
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
                        'No alerts found',
                        style: AppTextStyles.h6.copyWith(color: AppColors.grey600),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredAlerts.length,
                itemBuilder: (context, index) {
                  final alert = filteredAlerts[index];
                  return _buildAlertCard(alert);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text('Error loading alerts: $error'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<AlertModel> _filterAlerts(List<AlertModel> alerts) {
    var filtered = alerts;

    if (_selectedSpecies != null) {
      filtered = filtered.where((a) => a.species == _selectedSpecies).toList();
    }

    if (_selectedSeverity != null) {
      filtered = filtered.where((a) => a.severity == _selectedSeverity).toList();
    }

    return filtered;
  }

  Widget _buildAlertCard(AlertModel alert) {
    final severityColor = _getSeverityColor(alert.severity);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showAlertDetails(alert),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: severityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: severityColor),
                    ),
                    child: Text(
                      alert.severityLabel,
                      style: AppTextStyles.caption.copyWith(
                        color: severityColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (alert.verified)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Text(
                    DateTimeUtils.formatRelative(alert.timestamp),
                    style: AppTextStyles.caption.copyWith(color: AppColors.grey600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    _getSpeciesIcon(alert.species),
                    size: 32,
                    color: AppColors.wildlifeOrange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.species,
                          style: AppTextStyles.h6,
                        ),
                        const SizedBox(height: 4),
                        if (alert.description != null)
                          Text(
                            alert.description!,
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.grey600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppColors.grey600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${alert.latitude.toStringAsFixed(4)}, ${alert.longitude.toStringAsFixed(4)}',
                    style: AppTextStyles.caption.copyWith(color: AppColors.grey600),
                  ),
                  const Spacer(),
                  if (alert.confidence > 0)
                    Row(
                      children: [
                        Icon(
                          Icons.analytics,
                          size: 16,
                          color: AppColors.grey600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${(alert.confidence * 100).toStringAsFixed(0)}% confidence',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case AppConstants.severityCritical:
        return AppColors.severityCritical;
      case AppConstants.severityHigh:
        return AppColors.severityHigh;
      case AppConstants.severityMedium:
        return AppColors.severityMedium;
      case AppConstants.severityLow:
        return AppColors.severityLow;
      default:
        return AppColors.grey500;
    }
  }

  IconData _getSpeciesIcon(String species) {
    switch (species.toLowerCase()) {
      case 'tiger':
        return Icons.pets;
      case 'leopard':
        return Icons.pets;
      case 'elephant':
        return Icons.pets;
      case 'bear':
        return Icons.pets;
      default:
        return Icons.pets;
    }
  }

  void _showAlertDetails(AlertModel alert) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.grey300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Alert Details', style: AppTextStyles.h5),
              const SizedBox(height: 24),
              _buildDetailRow('Species', alert.species),
              _buildDetailRow('Severity', alert.severityLabel),
              _buildDetailRow('Time', DateTimeUtils.formatDateTime(alert.timestamp)),
              _buildDetailRow('Location', '${alert.latitude}, ${alert.longitude}'),
              if (alert.confidence > 0)
                _buildDetailRow(
                  'Confidence',
                  '${(alert.confidence * 100).toStringAsFixed(1)}%',
                ),
              if (alert.cameraId != null)
                _buildDetailRow('Camera ID', alert.cameraId!),
              if (alert.verified)
                _buildDetailRow('Verified By', alert.verifiedBy ?? 'Unknown'),
              const SizedBox(height: 24),
              if (!alert.verified)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Verify alert
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.verified),
                    label: const Text('Verify Alert'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTextStyles.subtitle2.copyWith(color: AppColors.grey600),
            ),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.body1),
          ),
        ],
      ),
    );
  }
}
