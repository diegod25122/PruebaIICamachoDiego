import 'dart:async';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/sensor_reading.dart';
import '../../domain/repositories/accelerometer_repository.dart';
import '../datasources/real_accelerometer_datasource.dart';
import '../datasources/simulated_accelerometer_datasource.dart';

/// Une el sensor real y el simulador en un solo stream. Al cambiar de
/// fuente solo se cambia la suscripción: la pantalla sigue siendo la misma.
class AccelerometerRepositoryImpl implements AccelerometerRepository {
  AccelerometerRepositoryImpl(this._real, this._simulated);

  final RealAccelerometerDataSource _real;
  final SimulatedAccelerometerDataSource _simulated;

  final StreamController<SensorReading> _controller =
      StreamController<SensorReading>.broadcast();
  StreamSubscription<double>? _subscription;
  SensorSource _source = SensorSource.real;
  bool _started = false;

  @override
  Stream<SensorReading> get readings {
    if (!_started) {
      _started = true;
      _listenActiveSource();
    }
    return _controller.stream;
  }

  @override
  SensorSource get source => _source;

  @override
  void setSource(SensorSource source) {
    if (source == _source) return;
    _source = source;
    if (_started) _listenActiveSource();
  }

  @override
  double get simulatedValue => _simulated.value;

  @override
  set simulatedValue(double value) => _simulated.value = value;

  @override
  Future<void> simulateBrake() => _simulated.simulateBrake(
        peak: AppConfig.simulatedBrakePeak,
        threshold: AppConfig.brakeThreshold,
      );

  void _listenActiveSource() {
    _subscription?.cancel();
    final source = _source;
    final stream = source == SensorSource.real
        ? _real.magnitudes()
        : _simulated.magnitudes();

    _subscription = stream.listen(
      (value) {
        if (_controller.isClosed) return;
        _controller.add(SensorReading(
          value: value,
          source: source,
          timestamp: DateTime.now(),
        ));
      },
      onError: (Object error) {
        if (!_controller.isClosed) _controller.addError(error);
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
