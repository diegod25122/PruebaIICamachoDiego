import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/geo_point.dart';
import '../../../sensor/domain/entities/sensor_reading.dart';
import '../../domain/entities/brake_event.dart';
import '../../domain/repositories/brake_event_repository.dart';

class SupabaseBrakeEventRepository implements BrakeEventRepository {
  SupabaseBrakeEventRepository(this._client);

  final SupabaseClient _client;
  static const _table = 'brake_events';

  @override
  Future<void> save(BrakeEvent event) async {
    await _client.from(_table).insert({
      'vehicle_id': AppConfig.vehicleId,
      'detected_at': event.detectedAt.toUtc().toIso8601String(),
      'magnitude': event.magnitude,
      'source': event.source.dbValue,
      'is_dangerous': event.isDangerous,
      'latitude': event.position?.latitude,
      'longitude': event.position?.longitude,
    });
  }

  @override
  Future<DateTime?> lastBrakeTime() async {
    final rows = await _client
        .from(_table)
        .select('detected_at')
        .eq('vehicle_id', AppConfig.vehicleId)
        .order('detected_at', ascending: false)
        .limit(1);
    if (rows.isEmpty) return null;
    return DateTime.parse(rows.first['detected_at'] as String);
  }

  @override
  Stream<BrakeEvent> watchDangerous() {
    late final StreamController<BrakeEvent> controller;
    RealtimeChannel? channel;

    controller = StreamController<BrakeEvent>(
      onListen: () {
        channel = _client
            .channel('brake-alerts-${DateTime.now().millisecondsSinceEpoch}')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: _table,
              callback: (payload) {
                final row = payload.newRecord;
                if (row['is_dangerous'] == true && !controller.isClosed) {
                  controller.add(_fromRow(row));
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        final c = channel;
        if (c != null) await _client.removeChannel(c);
      },
    );
    return controller.stream;
  }

  BrakeEvent _fromRow(Map<String, dynamic> row) {
    final lat = (row['latitude'] as num?)?.toDouble();
    final lng = (row['longitude'] as num?)?.toDouble();
    return BrakeEvent(
      detectedAt: DateTime.parse(row['detected_at'] as String),
      magnitude: (row['magnitude'] as num).toDouble(),
      source: SensorSource.fromDb(row['source'] as String?),
      isDangerous: row['is_dangerous'] == true,
      position: (lat != null && lng != null) ? GeoPoint(lat, lng) : null,
    );
  }
}
