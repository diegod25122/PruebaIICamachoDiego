import '../entities/sensor_reading.dart';

/// Única puerta de la app hacia el acelerómetro (real o simulado).
/// La interfaz nunca toca sensors_plus directamente.
abstract class AccelerometerRepository {
  /// Lecturas continuas de la fuente activa.
  Stream<SensorReading> get readings;

  SensorSource get source;

  /// Cambia entre el sensor real y el simulador sin cambiar de pantalla.
  void setSource(SensorSource source);

  /// Valor del control deslizante del simulador.
  double get simulatedValue;
  set simulatedValue(double value);

  /// Produce un frenazo completo en el simulador (pico corto sobre el umbral).
  Future<void> simulateBrake();

  void dispose();
}
