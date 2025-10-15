import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'sos_model.freezed.dart';
part 'sos_model.g.dart';

@freezed
class SOSModel with _$SOSModel {
  const factory SOSModel({
    required String id,
    required String userId,
    required String userName,
    required double latitude,
    required double longitude,
    required String status,
    required DateTime timestamp,
    String? phoneNumber,
    String? description,
    String? imageUrl,
    String? audioUrl,
    String? assignedTo,
    DateTime? respondedAt,
    DateTime? resolvedAt,
    @Default([]) List<String> responders,
    @Default({}) Map<String, dynamic> metadata,
  }) = _SOSModel;

  factory SOSModel.fromJson(Map<String, dynamic> json) =>
      _$SOSModelFromJson(json);
}

extension SOSModelExtension on SOSModel {
  LatLng get position => LatLng(latitude, longitude);

  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isResolved => status == 'resolved';
  bool get isCancelled => status == 'cancelled';

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  Duration? get responseTime {
    if (respondedAt == null) return null;
    return respondedAt!.difference(timestamp);
  }

  Duration? get resolutionTime {
    if (resolvedAt == null) return null;
    return resolvedAt!.difference(timestamp);
  }
}
