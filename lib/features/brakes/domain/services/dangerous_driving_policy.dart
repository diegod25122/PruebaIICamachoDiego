/// Regla del contrato:
/// - Otro frenazo ANTES de que pase un minuto → conducción peligrosa.
/// - El siguiente DESPUÉS de más de un minuto (o el primero) → solo se registra.
class DangerousDrivingPolicy {
  const DangerousDrivingPolicy({required this.window});

  final Duration window;

  bool isDangerous({
    required DateTime? previousBrake,
    required DateTime current,
  }) {
    if (previousBrake == null) return false;
    return current.difference(previousBrake) < window;
  }
}
