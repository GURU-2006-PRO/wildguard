import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class GeofencingMapView extends StatelessWidget {
  final MapController mapController;
  final List<Polygon> polygons;
  final List<Marker> markers;
  final Function(TapPosition, LatLng)? onTap;
  final bool isInteractive;
  final LatLng center;
  final double zoom;

  const GeofencingMapView({
    super.key,
    required this.mapController,
    this.polygons = const [],
    this.markers = const [],
    this.onTap,
    this.isInteractive = true,
    this.center = const LatLng(20.2285, 79.3483), // Tadoba center
    this.zoom = 12,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        center: center,
        zoom: zoom,
        onTap: onTap,
        interactiveFlags: isInteractive 
            ? InteractiveFlag.all 
            : InteractiveFlag.none,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
          userAgentPackageName: 'com.tadoba.forest.guardian',
        ),
        PolygonLayer(polygons: polygons),
        MarkerLayer(markers: markers),
      ],
    );
  }
}