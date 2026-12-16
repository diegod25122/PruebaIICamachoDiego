import 'package:dio/dio.dart';

import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/route_estimate.dart';

abstract class RouteDataSource {
  String get name;
  Future<RouteEstimate> fetch(GeoPoint from, GeoPoint to);
}

/// OpenRouteService (HeiGIT): clave gratuita, sin tarjeta.
/// La clave va en el header Authorization.
/// GET <baseUrl>/v2/directions/driving-car?start=lng,lat&end=lng,lat
class OrsRouteDataSource implements RouteDataSource {
  OrsRouteDataSource(this._dio, this._apiKey, {required this.baseUrl});

  /// Nueva: https://api.heigit.org/openrouteservice
  /// Antigua (obsoleta, 10 % de cuota): https://api.openrouteservice.org
  final String baseUrl;
  final Dio _dio;
  final String _apiKey;

  @override
  String get name => 'OpenRouteService';

  @override
  Future<RouteEstimate> fetch(GeoPoint from, GeoPoint to) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$baseUrl/v2/directions/driving-car',
      queryParameters: {
        'start': '${from.longitude},${from.latitude}',
        'end': '${to.longitude},${to.latitude}',
      },
      options: Options(headers: {
        'Authorization': _apiKey,
        'Accept': 'application/json, application/geo+json',
      }),
    );
    final features = res.data?['features'] as List?;
    if (features == null || features.isEmpty) {
      throw const RouteException('ORS no devolvió rutas');
    }
    final props = (features.first as Map<String, dynamic>)['properties']
        as Map<String, dynamic>;
    final summary = props['summary'] as Map<String, dynamic>;
    return RouteEstimate(
      distanceMeters: (summary['distance'] as num).toDouble(),
      durationSeconds: (summary['duration'] as num).toDouble(),
      provider: name,
    );
  }
}

/// OSRM (servidor de demostración): sin clave. Se usa como respaldo.
/// GET /route/v1/driving/lng,lat;lng,lat?overview=false
class OsrmRouteDataSource implements RouteDataSource {
  OsrmRouteDataSource(this._dio);

  final Dio _dio;

  @override
  String get name => 'OSRM';

  @override
  Future<RouteEstimate> fetch(GeoPoint from, GeoPoint to) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'https://router.project-osrm.org/route/v1/driving/'
      '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
      queryParameters: {'overview': 'false'},
    );
    final data = res.data;
    if (data == null || data['code'] != 'Ok') {
      throw RouteException('OSRM respondió ${data?['code']}');
    }
    final routes = data['routes'] as List?;
    if (routes == null || routes.isEmpty) {
      throw const RouteException('OSRM no devolvió rutas');
    }
    final route = routes.first as Map<String, dynamic>;
    return RouteEstimate(
      distanceMeters: (route['distance'] as num).toDouble(),
      durationSeconds: (route['duration'] as num).toDouble(),
      provider: name,
    );
  }
}