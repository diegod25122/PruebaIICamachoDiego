import 'dart:async';

/// Simulador del acelerómetro para la defensa.
///
/// Emite el valor del control deslizante cada 50 ms (igual que un sensor
/// real), así la lectura se ve actualizándose y pasa por el MISMO detector
/// de frenazos que el sensor real.
class SimulatedAccelerometerDataSource {
  SimulatedAccelerometerDataSource({
    this.tick = const Duration(milliseconds: 50),
  });

  final Duration tick;

  /// Valor del control deslizante.
  double value = 0;
  double? _override;

  Stream<double> magnitudes() =>
      Stream<double>.periodic(tick, (_) => _override ?? value);

  /// Frenazo completo: lectura baja → pico corto sobre el umbral → baja.
  Future<void> simulateBrake({
    required double peak,
    required double threshold,
    Duration spike = const Duration(milliseconds: 400),
  }) async {
    // Si el deslizador estaba sobre el umbral, se baja para que el pico
    // tenga un inicio y un fin claros.
    if (value >= threshold) value = 0;

    _override = value;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _override = peak;
    await Future<void>.delayed(spike);
    _override = null;
  }
}