import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/alert_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/logger.dart';

class AlertRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<AlertModel>> getAlertsStream() {
    return _firestore
        .collection(AppConstants.alertsCollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AlertModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  Future<List<AlertModel>> getAlerts({int limit = 100}) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.alertsCollection)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) {
        return AlertModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting alerts', e, stackTrace);
      return [];
    }
  }

  Future<List<AlertModel>> getRecentAlerts({int hours = 24}) async {
    try {
      final cutoffTime = DateTime.now().subtract(Duration(hours: hours));
      final snapshot = await _firestore
          .collection(AppConstants.alertsCollection)
          .where('timestamp', isGreaterThan: cutoffTime)
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs.map((doc) {
        return AlertModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting recent alerts', e, stackTrace);
      return [];
    }
  }

  Future<void> addAlert(AlertModel alert) async {
    try {
      await _firestore
          .collection(AppConstants.alertsCollection)
          .doc(alert.id)
          .set(alert.toJson());
      AppLogger.info('Alert added: ${alert.id}');
    } catch (e, stackTrace) {
      AppLogger.error('Error adding alert', e, stackTrace);
      rethrow;
    }
  }

  Future<void> updateAlert(String id, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection(AppConstants.alertsCollection)
          .doc(id)
          .update(data);
      AppLogger.info('Alert updated: $id');
    } catch (e, stackTrace) {
      AppLogger.error('Error updating alert', e, stackTrace);
      rethrow;
    }
  }

  Future<void> verifyAlert(String id, String verifiedBy) async {
    try {
      await _firestore
          .collection(AppConstants.alertsCollection)
          .doc(id)
          .update({
        'verified': true,
        'verifiedBy': verifiedBy,
      });
      AppLogger.info('Alert verified: $id');
    } catch (e, stackTrace) {
      AppLogger.error('Error verifying alert', e, stackTrace);
      rethrow;
    }
  }

  Future<List<AlertModel>> getAlertsBySpecies(String species) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.alertsCollection)
          .where('species', isEqualTo: species)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();
      return snapshot.docs.map((doc) {
        return AlertModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting alerts by species', e, stackTrace);
      return [];
    }
  }

  Future<List<AlertModel>> getAlertsBySeverity(String severity) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.alertsCollection)
          .where('severity', isEqualTo: severity)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();
      return snapshot.docs.map((doc) {
        return AlertModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting alerts by severity', e, stackTrace);
      return [];
    }
  }

  Future<List<AlertModel>> getAlertsInRadius({
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    try {
      // Note: This is a simplified version. For production, use GeoFirestore
      // or implement proper geospatial queries
      final allAlerts = await getRecentAlerts();
      return allAlerts.where((alert) {
        final distance = alert.distanceFrom(latitude, longitude);
        return distance <= radiusMeters;
      }).toList();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting alerts in radius', e, stackTrace);
      return [];
    }
  }

  Future<void> deleteAlert(String id) async {
    try {
      await _firestore
          .collection(AppConstants.alertsCollection)
          .doc(id)
          .delete();
      AppLogger.info('Alert deleted: $id');
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting alert', e, stackTrace);
      rethrow;
    }
  }
}
