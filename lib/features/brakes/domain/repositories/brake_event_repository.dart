import '../entities/brake_event.dart';

abstract class BrakeEventRepository {
  Future<void> save(BrakeEvent event);

  /// Momento del último frenazo registrado, o null si no hay ninguno.
  Future<DateTime?> lastBrakeTime();

  /// Frenazos de conducción peligrosa en tiempo real (para el supervisor).
  Stream<BrakeEvent> watchDangerous();
}
