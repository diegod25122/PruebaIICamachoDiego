String _two(int v) => v.toString().padLeft(2, '0');

/// 14:05:09 en hora local.
String formatTime(DateTime date) {
  final d = date.toLocal();
  return '${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';
}

/// 12.3 km o 850 m
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

/// 1 h 05 min o 18 min
String formatDuration(double seconds) {
  final totalMinutes = (seconds / 60).round();
  if (totalMinutes < 1) return 'menos de 1 min';
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '$m min';
  return '$h h ${_two(m)} min';
}
