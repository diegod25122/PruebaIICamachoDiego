import '../../../../core/utils/geo_point.dart';
import '../../../sensor/domain/entities/sensor_reading.dart';

/// Frenazo detectado y guardado.
class BrakeEvent {
  const BrakeEvent({
    required this.detectedAt,
    required this.magnitude,
    required this.source,
    required this.isDangerous,
    this.position,
  });

  final DateTime detectedAt;
  final double magnitude;
  final SensorSource source;

  /// true = segundo frenazo en menos de un minuto (se avisa al supervisor).
  final bool isDangerous;

  final GeoPoint? position;
}
