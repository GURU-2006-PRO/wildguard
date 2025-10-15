import '../../core/services/base_api_service.dart';
import '../../core/config/api_config.dart';
import '../models/location_update.dart';

class LocationService extends BaseApiService {
  Future<void> updateLocation(LocationUpdate location) async {
    await post(
      ApiConfig.locations,
      body: location.toJson(),
    );
  }

  Future<List<LocationUpdate>> getNearbyLocations(double latitude, double longitude, double radius) async {
    final response = await get(
      '${ApiConfig.nearbyLocations}?lat=$latitude&lon=$longitude&radius=$radius',
    );

    return (response as List)
        .map((json) => LocationUpdate.fromJson(json))
        .toList();
  }
}