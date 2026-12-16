import '../../../brakes/domain/entities/brake_event.dart';
import '../../../sensor/domain/entities/sensor_reading.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';

const Object _unset = Object();

class DriverState {
  const DriverState({
    this.reading = 0,
    this.source = SensorSource.real,
    this.simulatedValue = 0,
    this.sensorError,
    this.permission,
    this.lastPosition,
    this.lastSentAt,
    this.positionError,
    this.recentBrakes = const [],
    this.brakeError,
    this.isTracking = false,
  });

  /// Lectura actual del acelerómetro (m/s²).
  final double reading;
  final SensorSource source;
  final double simulatedValue;
  final String? sensorError;

  /// null = todavía se está pidiendo el permiso.
  final LocationPermissionResult? permission;
  final VehiclePosition? lastPosition;
  final DateTime? lastSentAt;
  final String? positionError;
  final bool isTracking;

  /// Últimos frenazos de esta sesión (el más reciente primero).
  final List<BrakeEvent> recentBrakes;
  final String? brakeError;

  bool get isSimulated => source == SensorSource.simulated;

  DriverState copyWith({
    double? reading,
    SensorSource? source,
    double? simulatedValue,
    Object? sensorError = _unset,
    Object? permission = _unset,
    Object? lastPosition = _unset,
    Object? lastSentAt = _unset,
    Object? positionError = _unset,
    List<BrakeEvent>? recentBrakes,
    Object? brakeError = _unset,
    bool? isTracking,
  }) {
    return DriverState(
      reading: reading ?? this.reading,
      source: source ?? this.source,
      simulatedValue: simulatedValue ?? this.simulatedValue,
      sensorError:
          identical(sensorError, _unset) ? this.sensorError : sensorError as String?,
      permission: identical(permission, _unset)
          ? this.permission
          : permission as LocationPermissionResult?,
      lastPosition: identical(lastPosition, _unset)
          ? this.lastPosition
          : lastPosition as VehiclePosition?,
      lastSentAt:
          identical(lastSentAt, _unset) ? this.lastSentAt : lastSentAt as DateTime?,
      positionError: identical(positionError, _unset)
          ? this.positionError
          : positionError as String?,
      recentBrakes: recentBrakes ?? this.recentBrakes,
      brakeError:
          identical(brakeError, _unset) ? this.brakeError : brakeError as String?,
      isTracking: isTracking ?? this.isTracking,
    );
  }
}
