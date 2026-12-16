/// Distancia y tiempo que faltan por carretera.
class RouteEstimate {
  const RouteEstimate({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.provider,
  });

  final double distanceMeters;
  final double durationSeconds;

  /// API que respondió (OpenRouteService u OSRM).
  final String provider;
}

class RouteException implements Exception {
  const RouteException(this.message);
  final String message;

  @override
  String toString() => 'RouteException: $message';
}
