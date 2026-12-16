import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// Acelerómetro real del teléfono mediante el plugin sensors_plus.
///
/// Se usa userAccelerometer, que ya resta la gravedad: con el teléfono
/// quieto la magnitud ronda 0, como pide el contrato. Se usa la magnitud
/// sqrt(x² + y² + z²) porque no depende de cómo esté puesto el teléfono
/// en el soporte del auto.
class RealAccelerometerDataSource {
  Stream<double> magnitudes() {
    return userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval, // ~50 lecturas por segundo
    ).map((e) => math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z));
  }
}
