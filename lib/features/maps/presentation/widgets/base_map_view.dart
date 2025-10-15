import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';

class BaseMapView extends StatelessWidget {
  final MapController? mapController;
  final List<Marker> markers;
  final List<CircleMarker> circles;
  final List<Polygon> polygons;
  final void Function(TapPosition, LatLng)? onTap;
  final LatLng? center;
  final double zoom;
  final bool enableInteraction;

  const BaseMapView({
    super.key,
    this.mapController,
    this.markers = const [],
    this.circles = const [],
    this.polygons = const [],
    this.onTap,
    this.center,
    this.zoom = 13,
    this.enableInteraction = true,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        center: center ?? const LatLng(20.2285, 79.3483), // Tadoba center
        zoom: zoom,
        onTap: onTap,
        interactiveFlags: enableInteraction ? InteractiveFlag.all : InteractiveFlag.none,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
          userAgentPackageName: 'com.tadoba.forest.guardian',
        ),
        if (polygons.isNotEmpty) PolygonLayer(polygons: polygons),
        if (circles.isNotEmpty) CircleLayer(circles: circles),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
      ],
    );
  }

  static Marker createMarker({
    required LatLng position,
    required String id,
    Color color = Colors.red,
    double size = 30,
    Widget Function(BuildContext)? markerBuilder,
  }) {
    return Marker(
      point: position,
      width: size,
      height: size,
      builder: markerBuilder ??
          (context) => Icon(
                Icons.location_on,
                color: color,
                size: size,
              ),
    );
  }

  static CircleMarker createCircle({
    required LatLng center,
    required String id,
    double radius = 1000,
    Color color = Colors.blue,
    double borderWidth = 2,
    Color borderColor = Colors.white,
  }) {
    return CircleMarker(
      point: center,
      radius: radius,
      color: color.withOpacity(0.3),
      borderColor: borderColor,
      borderStrokeWidth: borderWidth,
    );
  }
}