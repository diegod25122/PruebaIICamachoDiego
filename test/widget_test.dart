import 'package:flutter_test/flutter_test.dart';
import 'package:traslado_vehiculos/core/utils/geo_point.dart';
import 'package:traslado_vehiculos/features/brakes/domain/entities/brake_event.dart';
import 'package:traslado_vehiculos/features/brakes/domain/repositories/brake_event_repository.dart';
import 'package:traslado_vehiculos/features/brakes/domain/services/dangerous_driving_policy.dart';
import 'package:traslado_vehiculos/features/brakes/domain/usecases/register_brake.dart';
import 'package:traslado_vehiculos/features/chat/domain/entities/chat_message.dart';
import 'package:traslado_vehiculos/features/chat/domain/repositories/chat_repository.dart';
import 'package:traslado_vehiculos/features/sensor/domain/entities/sensor_reading.dart';
import 'package:traslado_vehiculos/features/sensor/domain/services/brake_detector.dart';

class _FakeBrakes implements BrakeEventRepository {
  final saved = <BrakeEvent>[];
  @override
  Future<void> save(BrakeEvent event) async => saved.add(event);
  @override
  Future<DateTime?> lastBrakeTime() async => null;
  @override
  Stream<BrakeEvent> watchDangerous() => const Stream.empty();
}

class _FakeChat implements ChatRepository {
  final sent = <String>[];
  @override
  Future<void> send(MessageSender sender, String content) async {
    if (sender == MessageSender.system) sent.add(content);
  }

  @override
  Stream<List<ChatMessage>> watchMessages() => const Stream.empty();
}

void main() {
  final t0 = DateTime(2026, 12, 17, 10);

  group('BrakeDetector (Lectura del sensor / frenazo)', () {
    BrakeDetector detector() => BrakeDetector(
          threshold: 6,
          minDuration: const Duration(milliseconds: 80),
          maxDuration: const Duration(milliseconds: 1000),
        );

    double? feed(BrakeDetector d, List<double> values) {
      double? result;
      for (var i = 0; i < values.length; i++) {
        result ??= d.process(values[i], t0.add(Duration(milliseconds: 50 * i)));
      }
      return result;
    }

    test('teléfono quieto (lectura ~0) no es frenazo', () {
      expect(feed(detector(), [0.1, 0.2, 0.1, 0.0, 0.1]), isNull);
    });

    test('pico corto sobre el umbral es un frenazo', () {
      expect(feed(detector(), [0, 9, 9, 9, 9, 0]), 9);
    });

    test('una sola muestra alta es ruido', () {
      expect(feed(detector(), [0, 12, 0]), isNull);
    });

    test('más de 1 s sobre el umbral no es una fracción de segundo', () {
      expect(feed(detector(), [0, ...List.filled(25, 8.0), 0]), isNull);
    });
  });

  group('DangerousDrivingPolicy', () {
    const policy = DangerousDrivingPolicy(window: Duration(minutes: 1));

    test('primer frenazo: no es peligroso', () {
      expect(policy.isDangerous(previousBrake: null, current: t0), isFalse);
    });

    test('segundo frenazo antes de un minuto: peligroso', () {
      expect(
        policy.isDangerous(
            previousBrake: t0, current: t0.add(const Duration(seconds: 30))),
        isTrue,
      );
    });

    test('siguiente frenazo después de más de un minuto: no peligroso', () {
      expect(
        policy.isDangerous(
            previousBrake: t0, current: t0.add(const Duration(seconds: 61))),
        isFalse,
      );
    });
  });

  group('RegisterBrake', () {
    test('aislado se guarda con posición y sin mensaje; el segundo avisa',
        () async {
      final brakes = _FakeBrakes();
      final chat = _FakeChat();
      final register = RegisterBrake(
          brakes, chat, const DangerousDrivingPolicy(window: Duration(minutes: 1)));
      await register.prime();

      const pos = GeoPoint(-0.2, -78.5);
      await register(
          magnitude: 9, source: SensorSource.simulated, detectedAt: t0, position: pos);
      expect(brakes.saved.single.isDangerous, isFalse);
      expect(brakes.saved.single.position, pos);
      expect(chat.sent, isEmpty);

      await register(
          magnitude: 9,
          source: SensorSource.simulated,
          detectedAt: t0.add(const Duration(seconds: 20)),
          position: pos);
      expect(brakes.saved.last.isDangerous, isTrue);
      expect(chat.sent, hasLength(1));

      await register(
          magnitude: 9,
          source: SensorSource.simulated,
          detectedAt: t0.add(const Duration(minutes: 3)),
          position: pos);
      expect(brakes.saved.last.isDangerous, isFalse);
      expect(chat.sent, hasLength(1));
    });
  });
}
