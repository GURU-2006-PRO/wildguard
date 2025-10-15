import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../services/geofencing_service.dart';
import '../../utils/map_utils.dart';

class GeofenceMapPage extends ConsumerStatefulWidget {
  const GeofenceMapPage({super.key});

  @override
  ConsumerState<GeofenceMapPage> createState() => _GeofenceMapPageState();
}

class _GeofenceMapPageState extends ConsumerState<GeofenceMapPage> {
  final MapController _mapController = MapController();
  List<Polygon> _geofences = [];
  List<LatLng> _currentPolygonPoints = [];
  bool _isDrawingMode = false;

  // Center of Tadoba National Park
  static final LatLng _center = LatLng(20.2285, 79.3483);

  void _onMapTap(LatLng position) {
    if (!_isDrawingMode) return;

    setState(() {
      _currentPolygonPoints.add(position);
      if (_currentPolygonPoints.length >= 3) {
        _updateCurrentGeofence();
      }
    });
  }

  void _updateCurrentGeofence() {
    final List<LatLng> points = List.from(_currentPolygonPoints);
    if (points.length < 3) return;

    setState(() {
      _geofences.removeWhere((polygon) => polygon.points == _currentPolygonPoints);
      _geofences.add(MapUtils.createPolygon(
        points: points,
        id: 'current_geofence',
        color: AppColors.forestGreen,
        borderWidth: 2,
        borderColor: AppColors.forestGreen,
      ));
    });
  }

  void _saveGeofence() {
    if (_currentPolygonPoints.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please draw a complete area with at least 3 points'),
        ),
      );
      return;
    }

    final String geofenceId = 'geofence_${DateTime.now().millisecondsSinceEpoch}';
    final Polygon savedGeofence = MapUtils.createPolygon(
      points: List.from(_currentPolygonPoints),
      id: geofenceId,
      color: AppColors.forestGreen,
      borderWidth: 2,
      borderColor: AppColors.forestGreen,
    );

    setState(() {
      _geofences.removeWhere((polygon) => polygon.points == _currentPolygonPoints);
      _geofences.add(savedGeofence);
      _currentPolygonPoints.clear();
      _isDrawingMode = false;
    });

    // Save to GeofencingService
    ref.read(geofencingServiceProvider).addGeofence(
          id: geofenceId,
          points: savedGeofence.points,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Geofence area saved successfully'),
      ),
    );
  }

  void _clearCurrentGeofence() {
    setState(() {
      _currentPolygonPoints.clear();
      _geofences.removeWhere((polygon) => 
        polygon.points == _currentPolygonPoints ||
        polygon.points.toString().contains('current_geofence'));
    });
  }

  void _deleteGeofence(String geofenceId) {
    setState(() {
      _geofences.removeWhere((polygon) => polygon == _geofences.firstWhere(
        (p) => p.points == _geofences.firstWhere((g) => g.points.toString().contains(geofenceId)).points,
        orElse: () => MapUtils.createPolygon(points: [], id: ''),
      ));
    });
    ref.read(geofencingServiceProvider).removeGeofence(geofenceId);
  }

  @override
  void initState() {
    super.initState();
    // Load existing geofences
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final geofences = ref.read(geofencingServiceProvider).getGeofences();
      setState(() {
        _geofences.addAll(geofences.map((entry) => MapUtils.createPolygon(
              points: entry.points,
              id: entry.id,
              color: AppColors.forestGreen,
              borderWidth: 2,
              borderColor: AppColors.forestGreen,
            )));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geofence Management'),
        backgroundColor: AppColors.forestGreen,
        actions: [
          if (_isDrawingMode)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearCurrentGeofence,
              tooltip: 'Clear current drawing',
            ),
          IconButton(
            icon: Icon(_isDrawingMode ? Icons.save : Icons.edit),
            onPressed: _isDrawingMode ? _saveGeofence : () => setState(() => _isDrawingMode = true),
            tooltip: _isDrawingMode ? 'Save geofence' : 'Start drawing',
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 12,
              onTap: (_, position) => _onMapTap(position),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.tadoba.forest.guardian',
              ),
              PolygonLayer(
                polygons: _geofences,
              ),
              MarkerLayer(
                markers: _currentPolygonPoints.map((point) => 
                  MapUtils.createMarker(
                    position: point,
                    key: point.toString(),
                    color: AppColors.forestGreen,
                  ),
                ).toList(),
              ),
            ],
          ),
          if (_isDrawingMode)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Card(
                color: AppColors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Drawing Mode',
                        style: AppTextStyles.h6.copyWith(
                          color: AppColors.forestGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap on the map to create geofence points. Add at least 3 points to create a valid area.',
                        style: AppTextStyles.body2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Points: ${_currentPolygonPoints.length}',
                        style: AppTextStyles.subtitle2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}