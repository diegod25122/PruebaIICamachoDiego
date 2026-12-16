import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../brakes/domain/usecases/register_brake.dart';
import '../../../sensor/domain/entities/sensor_reading.dart';
import '../../../sensor/domain/repositories/accelerometer_repository.dart';
import '../../../sensor/domain/services/brake_detector.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../../tracking/domain/repositories/location_repositories.dart';
import 'driver_state.dart';

/// Lógica de la pantalla del conductor. La interfaz solo habla con este
/// cubit; el cubit usa repositorios (sensor, GPS, Supabase).
class DriverCubit extends Cubit<DriverState> {
  DriverCubit({
    required this._sensor,
    required this._location,
    required this._positions,
    required this._registerBrake,
    required this._detector,
  })  : super(const DriverState());

  final AccelerometerRepository _sensor;
  final LocationRepository _location;
  final PositionRepository _positions;
  final RegisterBrake _registerBrake;
  final BrakeDetector _detector;

  StreamSubscription<SensorReading>? _sensorSub;
  Timer? _positionTimer;
  DateTime _lastUiUpdate = DateTime.fromMillisecondsSinceEpoch(0);
  bool _stopped = false;

  Future<void> start() async {
    _sensorSub = _sensor.readings.listen(
      _onReading,
      onError: (Object e) {
        debugPrint('[SENSOR] $e');
        _safeEmit(state.copyWith(
          sensorError: 'No se pudo leer el acelerómetro. Usa el modo simulado.',
        ));
      },
    );
    unawaited(_registerBrake.prime());
    await requestLocation();
  }

  // ── Acelerómetro ──────────────────────────────────────────────────────

  void _onReading(SensorReading r) {
    final peak = _detector.process(r.value, r.timestamp);
    if (peak != null) unawaited(_onBrake(peak, r.source, r.timestamp));

    // La pantalla se refresca 10 veces por segundo (el detector procesa todo).
    final now = DateTime.now();
    if (now.difference(_lastUiUpdate) >= const Duration(milliseconds: 100) ||
        peak != null) {
      _lastUiUpdate = now;
      _safeEmit(state.copyWith(reading: r.value, source: r.source));
    }
  }

  Future<void> _onBrake(
      double magnitude, SensorSource source, DateTime detectedAt) async {
    // Se usa la última posición del GPS (se actualiza cada 15 s) para no
    // retrasar el registro del frenazo esperando al GPS.
    final position = state.lastPosition;
    try {
      final event = await _registerBrake(
        magnitude: magnitude,
        source: source,
        detectedAt: detectedAt,
        position: position?.point,
      );
      final brakes = [event, ...state.recentBrakes].take(5).toList();
      _safeEmit(state.copyWith(recentBrakes: brakes, brakeError: null));
    } catch (e) {
      debugPrint('[FRENAZO] $e');
      _safeEmit(state.copyWith(
          brakeError: 'No se pudo guardar el frenazo. Revisa la conexión.'));
    }
  }

  void setSimulated(bool simulated) {
    final source = simulated ? SensorSource.simulated : SensorSource.real;
    _detector.reset();
    _sensor.setSource(source);
    _safeEmit(state.copyWith(source: source, sensorError: null));
  }

  void setSimulatedValue(double value) {
    _sensor.simulatedValue = value;
    _safeEmit(state.copyWith(simulatedValue: value));
  }

  Future<void> simulateBrake() async {
    await _sensor.simulateBrake();
    _safeEmit(state.copyWith(simulatedValue: _sensor.simulatedValue));
  }

  // ── Ubicación ────────────────────────────────────────────────────────

  Future<void> requestLocation() async {
    _safeEmit(state.copyWith(permission: null));
    final result = await _location.ensurePermission();
    _safeEmit(state.copyWith(permission: result));
    if (result == LocationPermissionResult.granted) _startTracking();
  }

  Future<void> openSettings() async {
    if (state.permission == LocationPermissionResult.serviceDisabled) {
      await _location.openLocationSettings();
    } else {
      await _location.openAppSettings();
    }
  }

  void _startTracking() {
    if (_stopped) return;
    _positionTimer?.cancel();
    _safeEmit(state.copyWith(isTracking: true));
    unawaited(_sendPosition());
    _positionTimer =
        Timer.periodic(AppConfig.positionInterval, (_) => _sendPosition());
  }

  Future<void> _sendPosition() async {
    if (_stopped) return;
    final VehiclePosition? position = await _location.currentPosition();
    if (_stopped) return;
    if (position == null) {
      _safeEmit(state.copyWith(
          positionError: 'No se pudo obtener la ubicación del GPS.'));
      return;
    }
    try {
      await _positions.save(position);
      _safeEmit(state.copyWith(
        lastPosition: position,
        lastSentAt: DateTime.now(),
        positionError: null,
      ));
    } catch (e) {
      debugPrint('[POSICION] $e');
      _safeEmit(state.copyWith(
        lastPosition: position,
        positionError: 'No se pudo enviar la posición. Revisa la conexión.',
      ));
    }
  }

  // ── Salir ────────────────────────────────────────────────────────────

  /// Selección de rol, escenario 2: deja de enviar posiciones.
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    _positionTimer?.cancel();
    _positionTimer = null;
    await _sensorSub?.cancel();
    _sensorSub = null;
    _sensor.dispose();
    debugPrint('[CONDUCTOR] Envío de posiciones detenido');
  }

  void _safeEmit(DriverState s) {
    if (!isClosed) emit(s);
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}
