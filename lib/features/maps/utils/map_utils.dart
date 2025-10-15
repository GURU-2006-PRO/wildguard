import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';

class MapUtils {
  static Marker createMarker({
    required LatLng position,
    required String key,
    Color color = Colors.red,
    double size = 30,
    Widget? child,
  }) {
    return Marker(
      width: size,
      height: size,
      point: position,
      child: child ?? Icon(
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
      useRadiusInMeter: true,
      color: color.withOpacity(0.3),
      borderColor: borderColor,
      borderStrokeWidth: borderWidth,
    );
  }

  static Polygon createPolygon({
    required List<LatLng> points,
    required String id,
    Color color = Colors.blue,
    double borderWidth = 2,
    Color borderColor = Colors.white,
  }) {
    return Polygon(
      points: points,
      color: color.withOpacity(0.3),
      borderColor: borderColor,
      borderStrokeWidth: borderWidth,
    );
  }

  static TileLayer createTileLayer() {
    return TileLayer(
      urlTemplate: 'https://mt1.google.com/vt/lyrs=s&x={x}&y={y}&z={z}',
      userAgentPackageName: 'com.tadoba.forest.guardian',
      maxZoom: 20,
    );
  }

  /// Calculate the area of a polygon in square meters
  static double calculateArea(List<LatLng> points) {
    if (points.length < 3) return 0;
    
    double area = 0;
    final int j = points.length - 1;
    
    for (int i = 0; i < points.length; i++) {
      area += (points[j].longitude + points[i].longitude) * 
              (points[j].latitude - points[i].latitude);
    }
    
    // Convert to square meters (approximate using the Earth's radius)
    area = (area.abs() * 111319.9 * 111319.9) / 2;
    return area;
  }

  /// Calculate the perimeter of a polygon in meters
  static double calculatePerimeter(List<LatLng> points) {
    if (points.length < 2) return 0;
    
    double perimeter = 0;
    final Distance distance = const Distance();
    
    for (int i = 0; i < points.length; i++) {
      final nextIndex = (i + 1) % points.length;
      perimeter += distance.as(
        LengthUnit.Meter,
        points[i],
        points[nextIndex],
      );
    }
    
    return perimeter;
  }

  /// Format area for display
  static String formatArea(double areaInSquareMeters) {
    if (areaInSquareMeters < 10000) {
      return '${areaInSquareMeters.toStringAsFixed(1)} m²';
    } else {
      final areaInHectares = areaInSquareMeters / 10000;
      return '${areaInHectares.toStringAsFixed(2)} ha';
    }
  }

  /// Format perimeter for display
  static String formatPerimeter(double perimeterInMeters) {
    if (perimeterInMeters < 1000) {
      return '${perimeterInMeters.toStringAsFixed(1)} m';
    } else {
      final perimeterInKm = perimeterInMeters / 1000;
      return '${perimeterInKm.toStringAsFixed(2)} km';
    }
  }
}