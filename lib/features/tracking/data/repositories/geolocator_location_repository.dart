import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/location_repositories.dart';

class GeolocatorLocationRepository implements LocationRepository {
  @override
  Future<LocationPermissionResult> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationPermissionResult.deniedForever;
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return LocationPermissionResult.denied;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationPermissionResult.serviceDisabled;
    }
    return LocationPermissionResult.granted;
  }

  @override
  Future<VehiclePosition?> currentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return _toEntity(position);
    } catch (e) {
      debugPrint('[GPS] getCurrentPosition falló: $e');
      try {
        final last = await Geolocator.getLastKnownPosition();
        return last == null ? null : _toEntity(last);
      } catch (_) {
        return null;
      }
    }
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  VehiclePosition _toEntity(Position p) => VehiclePosition(
        point: GeoPoint(p.latitude, p.longitude),
        recordedAt: DateTime.now(),
        accuracy: p.accuracy,
        speed: p.speed,
      );
}
