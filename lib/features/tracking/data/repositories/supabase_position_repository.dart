import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/location_repositories.dart';

class SupabasePositionRepository implements PositionRepository {
  SupabasePositionRepository(this._client);

  final SupabaseClient _client;
  static const _table = 'vehicle_positions';

  @override
  Future<void> save(VehiclePosition position) async {
    await _client.from(_table).insert({
      'vehicle_id': AppConfig.vehicleId,
      'latitude': position.point.latitude,
      'longitude': position.point.longitude,
      'accuracy': position.accuracy,
      'speed': position.speed,
      'recorded_at': position.recordedAt.toUtc().toIso8601String(),
    });
  }

  @override
  Future<VehiclePosition?> latest() async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('vehicle_id', AppConfig.vehicleId)
        .order('recorded_at', ascending: false)
        .limit(1);
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Stream<VehiclePosition?> watchLatest() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('vehicle_id', AppConfig.vehicleId)
        .order('recorded_at', ascending: false)
        .limit(1)
        .map((rows) => rows.isEmpty ? null : _fromRow(rows.first));
  }

  VehiclePosition _fromRow(Map<String, dynamic> row) => VehiclePosition(
        point: GeoPoint(
          (row['latitude'] as num).toDouble(),
          (row['longitude'] as num).toDouble(),
        ),
        recordedAt: DateTime.parse(row['recorded_at'] as String),
        accuracy: (row['accuracy'] as num?)?.toDouble(),
        speed: (row['speed'] as num?)?.toDouble(),
      );
}
