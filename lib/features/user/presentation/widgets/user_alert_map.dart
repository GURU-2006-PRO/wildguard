import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/alert_model.dart';
import '../../../../core/services/location_service.dart';
import '../../../admin/data/alert_repository.dart';
import '../../../admin/presentation/providers/alert_provider.dart';
import '../../../maps/utils/map_utils.dart';

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

class UserAlertMap extends ConsumerStatefulWidget {
  const UserAlertMap({super.key});

  @override
  ConsumerState<UserAlertMap> createState() => _UserAlertMapState();
}

class _UserAlertMapState extends ConsumerState<UserAlertMap> {
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  List<CircleMarker> _circles = [];
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    final location = await ref.read(locationServiceProvider).getCurrentLatLng();
    if (location != null && mounted) {
      setState(() {
        _currentLocation = location;
      });
      _mapController.move(location, _mapController.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertsAsync = ref.watch(alertsStreamProvider);

    return alertsAsync.when(
      data: (alerts) {
        _updateMarkers(alerts);
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation ?? LatLng(
                  AppConstants.defaultLatitude,
                  AppConstants.defaultLongitude,
                ),
                initialZoom: 14,
                onMapReady: () {
                  if (_currentLocation != null) {
                    _mapController.move(_currentLocation!, 14);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: AppConstants.mapTileUrl,
                  userAgentPackageName: AppConstants.mapUserAgent,
                ),
                MarkerLayer(markers: _markers),
                CircleLayer(circles: _circles),
              ],
            ),
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent Alerts', style: AppTextStyles.h6),
                      const SizedBox(height: 8),
                      Text(
                        '${alerts.length} wildlife sightings in your area',
                        style: AppTextStyles.body2.copyWith(color: AppColors.grey600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }

  void _updateMarkers(List<AlertModel> alerts) {
    final markers = <Marker>[];
    final circles = <CircleMarker>[];

    for (final alert in alerts) {
      markers.add(
        MapUtils.createMarker(
          position: alert.position,
          key: alert.id,
          color: _getSeverityColor(alert.severity),
          child: Column(
            children: [
              Icon(Icons.location_on, color: _getSeverityColor(alert.severity)),
              Text(alert.species, style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );

      circles.add(
        MapUtils.createCircle(
          center: alert.position,
          id: alert.id,
          radius: 200,
          color: _getSeverityColor(alert.severity).withOpacity(0.2),
          borderColor: _getSeverityColor(alert.severity),
        ),
      );
    }

    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case AppConstants.severityCritical:
        return AppColors.severityCritical;
      case AppConstants.severityHigh:
        return AppColors.severityHigh;
      case AppConstants.severityMedium:
        return AppColors.severityMedium;
      default:
        return AppColors.severityLow;
    }
  }
}
