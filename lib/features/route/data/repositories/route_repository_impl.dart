import 'package:flutter/foundation.dart';

import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/route_repository.dart';
import '../datasources/route_datasources.dart';

/// Prueba las APIs en orden (OpenRouteService y luego OSRM). Si todas
/// fallan, lanza la excepción y la pantalla muestra el mensaje de error.
class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl(this._sources);

  final List<RouteDataSource> _sources;

  @override
  Future<RouteEstimate> estimate({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    Object? lastError;
    for (final source in _sources) {
      try {
        return await source.fetch(from, to);
      } catch (e) {
        debugPrint('[RUTA] ${source.name} falló: $e');
        lastError = e;
      }
    }
    throw lastError ?? const RouteException('Sin APIs de rutas configuradas');
  }
}
