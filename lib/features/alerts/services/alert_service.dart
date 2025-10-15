import '../../core/services/base_api_service.dart';
import '../../core/config/api_config.dart';
import '../models/alert.dart';

class AlertService extends BaseApiService {
  Future<void> createAlert(Alert alert) async {
    await post(
      ApiConfig.alerts,
      body: alert.toJson(),
    );
  }

  Future<List<Alert>> getAlerts({
    AlertType? type,
    AlertStatus? status,
    DateTime? since,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    final queryParams = <String>[];
    
    if (type != null) {
      queryParams.add('type=${type.toString().split('.').last}');
    }
    if (status != null) {
      queryParams.add('status=${status.toString().split('.').last}');
    }
    if (since != null) {
      queryParams.add('since=${since.toIso8601String()}');
    }
    if (latitude != null && longitude != null && radius != null) {
      queryParams.add('lat=$latitude&lon=$longitude&radius=$radius');
    }

    final queryString = queryParams.isEmpty ? '' : '?${queryParams.join('&')}';
    final response = await get('${ApiConfig.alerts}$queryString');

    return (response as List)
        .map((json) => Alert.fromJson(json))
        .toList();
  }

  Future<void> updateAlertStatus(String alertId, AlertStatus status) async {
    await post(
      '${ApiConfig.alerts}/$alertId/status',
      body: {'status': status.toString().split('.').last},
    );
  }
}