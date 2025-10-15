class Polygon {
  final String polygonId;
  final List<LatLng> points;
  final Color color;
  final Color borderColor;
  final double borderStrokeWidth;

  Polygon({
    required this.polygonId,
    required this.points,
    required this.color,
    required this.borderColor,
    required this.borderStrokeWidth,
  });
}