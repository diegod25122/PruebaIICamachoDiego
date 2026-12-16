import '../../../../core/utils/geo_point.dart';

/// Posición del vehículo enviada por el teléfono del conductor.
class VehiclePosition {
  const VehiclePosition({
    required this.point,
    required this.recordedAt,
    this.accuracy,
    this.speed,
  });

  final GeoPoint point;
  final DateTime recordedAt;
  final double? accuracy;
  final double? speed;
}

/// Resultado de pedir el permiso de ubicación.
enum LocationPermissionResult { granted, denied, deniedForever, serviceDisabled }
