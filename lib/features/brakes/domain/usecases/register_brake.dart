import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/geo_point.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../sensor/domain/entities/sensor_reading.dart';
import '../entities/brake_event.dart';
import '../repositories/brake_event_repository.dart';
import '../services/dangerous_driving_policy.dart';

/// Caso de uso: registrar un frenazo detectado.
///
/// - Frenazo aislado → se guarda con la posición, sin aviso.
/// - Segundo frenazo en menos de un minuto → se guarda marcado como
///   peligroso (el supervisor lo recibe por Realtime) y se publica un
///   mensaje del sistema en el chat.
class RegisterBrake {
  RegisterBrake(this._brakes, this._chat, this._policy);

  final BrakeEventRepository _brakes;
  final ChatRepository _chat;
  final DangerousDrivingPolicy _policy;

  DateTime? _lastBrake;
  bool _primed = false;

  /// Carga el último frenazo guardado ("Dado que ya se registró un frenazo").
  Future<void> prime() async {
    if (_primed) return;
    _primed = true;
    try {
      _lastBrake = await _brakes.lastBrakeTime();
    } catch (_) {
      // Sin conexión: se empieza sin frenazo previo.
    }
  }

  Future<BrakeEvent> call({
    required double magnitude,
    required SensorSource source,
    required DateTime detectedAt,
    required GeoPoint? position,
  }) async {
    // Se decide y se actualiza el "último frenazo" ANTES de cualquier await,
    // así dos frenazos muy seguidos nunca se evalúan con el mismo dato.
    final dangerous =
        _policy.isDangerous(previousBrake: _lastBrake, current: detectedAt);
    _lastBrake = detectedAt;

    final event = BrakeEvent(
      detectedAt: detectedAt,
      magnitude: magnitude,
      source: source,
      isDangerous: dangerous,
      position: position,
    );

    await _brakes.save(event);

    if (dangerous) {
      await _chat.send(
        MessageSender.system,
        'ALERTA: conducción peligrosa. Dos frenazos en menos de un minuto '
        '(último a las ${formatTime(detectedAt)}).',
      );
    }
    return event;
  }
}
