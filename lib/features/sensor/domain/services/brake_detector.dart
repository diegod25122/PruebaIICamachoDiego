/// Reconoce un frenazo brusco: una desaceleración fuerte (lectura sobre el
/// umbral) que dura una fracción de segundo.
///
/// - La lectura sube sobre [threshold] y vuelve a bajar.
/// - Si estuvo arriba entre [minDuration] y [maxDuration] → es un frenazo.
/// - Más corto que [minDuration] = ruido de una sola muestra.
/// - Más largo que [maxDuration] = no es "una fracción de segundo".
///
/// Clase pura (sin Flutter) para poder probarla con tests.
class BrakeDetector {
  BrakeDetector({
    required this.threshold,
    required this.minDuration,
    required this.maxDuration,
  });

  final double threshold;
  final Duration minDuration;
  final Duration maxDuration;

  DateTime? _aboveSince;
  double _peak = 0;

  /// Procesa una lectura. Devuelve la magnitud máxima cuando se completa un
  /// frenazo; si no, devuelve null.
  double? process(double value, DateTime at) {
    if (value >= threshold) {
      _aboveSince ??= at;
      if (value > _peak) _peak = value;
      return null;
    }

    final since = _aboveSince;
    if (since == null) return null;

    final duration = at.difference(since);
    final peak = _peak;
    _aboveSince = null;
    _peak = 0;

    if (duration >= minDuration && duration <= maxDuration) return peak;
    return null;
  }

  void reset() {
    _aboveSince = null;
    _peak = 0;
  }
}
