import 'package:latlong2/latlong.dart' as ll;

class Location {
  final double latitude;
  final double longitude;

  const Location({required this.latitude, required this.longitude});

  factory Location.fromLatLng(ll.LatLng latLng) {
    return Location(latitude: latLng.latitude, longitude: latLng.longitude);
  }

  ll.LatLng toLatLng() {
    return ll.LatLng(latitude, longitude);
  }

  static Location fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}