import '../../core/services/base_api_service.dart';
import '../../core/config/api_config.dart';
import '../models/incident.dart';

class IncidentService extends BaseApiService {
  Future<void> reportIncident(Incident incident) async {
    await post(
      ApiConfig.incidents,
      body: incident.toJson(),
    );
  }

  Future<List<Incident>> getIncidents({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
  }) async {
    final queryParams = <String>[];
    if (startDate != null) {
      queryParams.add('start=${startDate.toIso8601String()}');
    }
    if (endDate != null) {
      queryParams.add('end=${endDate.toIso8601String()}');
    }
    if (type != null) {
      queryParams.add('type=$type');
    }

    final queryString = queryParams.isEmpty ? '' : '?${queryParams.join('&')}';
    final response = await get('${ApiConfig.incidents}$queryString');

    return (response as List)
        .map((json) => Incident.fromJson(json))
        .toList();
  }
}