/// De dónde viene la lectura del acelerómetro.
enum SensorSource {
  real('REAL', 'real'),
  simulated('SIMULADA', 'simulado');

  const SensorSource(this.label, this.dbValue);

  /// Texto que se muestra en pantalla.
  final String label;

  /// Valor que se guarda en la base de datos.
  final String dbValue;

  static SensorSource fromDb(String? value) =>
      value == 'simulado' ? SensorSource.simulated : SensorSource.real;
}

/// Lectura del acelerómetro: magnitud de la aceleración SIN gravedad (m/s²).
/// Con el teléfono quieto sobre la mesa ronda 0.
class SensorReading {
  const SensorReading({
    required this.value,
    required this.source,
    required this.timestamp,
  });

  final double value;
  final SensorSource source;
  final DateTime timestamp;
}
