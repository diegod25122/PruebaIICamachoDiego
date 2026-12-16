import '../../../../core/utils/geo_point.dart';
import '../entities/route_estimate.dart';

abstract class RouteRepository {
  /// Lanza una excepción si no se puede calcular.
  Future<RouteEstimate> estimate({required GeoPoint from, required GeoPoint to});
}
