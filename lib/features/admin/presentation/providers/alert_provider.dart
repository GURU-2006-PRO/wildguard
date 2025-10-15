import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/alert_repository.dart';
import '../../../../core/models/alert_model.dart';

// Repository provider
final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  return AlertRepository();
});

// Stream provider for alerts
final alertsStreamProvider = StreamProvider<List<AlertModel>>((ref) {
  final repository = ref.watch(alertRepositoryProvider);
  return repository.getAlertsStream();
});

// Provider for recent alerts
final recentAlertsProvider = FutureProvider<List<AlertModel>>((ref) {
  final repository = ref.watch(alertRepositoryProvider);
  return repository.getRecentAlerts();
});

// Provider for alerts by species
final alertsBySpeciesProvider = FutureProvider.family<List<AlertModel>, String>((ref, species) {
  final repository = ref.watch(alertRepositoryProvider);
  return repository.getAlertsBySpecies(species);
});

// Provider for alerts by severity
final alertsBySeverityProvider = FutureProvider.family<List<AlertModel>, String>((ref, severity) {
  final repository = ref.watch(alertRepositoryProvider);
  return repository.getAlertsBySeverity(severity);
});

// Provider for alerts in radius
final alertsInRadiusProvider = FutureProvider.family<List<AlertModel>, Map<String, double>>((ref, params) {
  final repository = ref.watch(alertRepositoryProvider);
  return repository.getAlertsInRadius(
    latitude: params['latitude']!,
    longitude: params['longitude']!,
    radiusMeters: params['radiusMeters']!,
  );
});
