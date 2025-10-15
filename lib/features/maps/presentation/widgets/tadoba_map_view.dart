import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../maps/utils/map_utils.dart';

class TadobaMapView extends StatefulWidget {
  const TadobaMapView({super.key});

  @override
  State<TadobaMapView> createState() => _TadobaMapViewState();
}

class _TadobaMapViewState extends State<TadobaMapView> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  List<Marker> _markers = [];

  // Tadoba Tiger Reserve coordinates
  static const LatLng _tadobaCenter = LatLng(20.2316, 79.3996);
  
  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Request location permission
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
      
      // Get current location
      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _updateMarkers();
        });
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  void _updateMarkers() {
    if (_currentPosition != null) {
      setState(() {
        _markers = [
          MapUtils.createMarker(
            position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            key: 'current_location',
            child: const Icon(Icons.my_location, color: AppColors.forestGreen),
          )
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _tadobaCenter,
          initialZoom: 12,
          onTap: (_, __) => setState(() {}),
        ),
        children: [
          MapUtils.createTileLayer(),
          MarkerLayer(markers: _markers),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mapController.move(_tadobaCenter, 12);
        },
        child: const Icon(Icons.center_focus_strong),
        tooltip: 'Center on Tadoba',
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}