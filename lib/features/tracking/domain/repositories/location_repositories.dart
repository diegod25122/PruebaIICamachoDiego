import '../entities/vehicle_position.dart';

/// GPS del teléfono (plugin geolocator detrás de esta interfaz).
abstract class LocationRepository {
  /// Pide el permiso de ubicación si hace falta.
  Future<LocationPermissionResult> ensurePermission();

  /// Posición actual, o null si no se pudo obtener.
  Future<VehiclePosition?> currentPosition();

  /// Abre los ajustes de la app (permiso negado para siempre).
  Future<void> openAppSettings();

  /// Abre los ajustes de ubicación (GPS apagado).
  Future<void> openLocationSettings();
}

/// Posiciones guardadas en Supabase.
abstract class PositionRepository {
  Future<void> save(VehiclePosition position);

  /// Última posición guardada, o null si todavía no hay ninguna.
  Future<VehiclePosition?> latest();

  /// Última posición en tiempo real (Realtime).
  Stream<VehiclePosition?> watchLatest();
}
