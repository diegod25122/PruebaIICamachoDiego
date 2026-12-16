/// Configuración central de la app. Todos los valores "quemados" del
/// contrato están aquí (no hay gestión de usuarios).
class AppConfig {
  AppConfig._();

  // ── Supabase ─────────────────────────────────────────────────────────
  // Project URL (sin /rest/v1) y la Publishable key (sb_publishable_...).
 
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://oqprlafyklmioyrjvqhb.supabase.co',
  );
  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_5b1SRlCmcxEVYh-jtYpueA_pWjztnSw',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.startsWith('https://') && !supabaseKey.startsWith('PEGA_AQUI');

  // ── API de rutas ─────────────────────────────────────────────────────
  // OpenRouteService (principal). Si se deja vacío se usa solo OSRM.
  static const String orsApiKey = String.fromEnvironment(
    'ORS_API_KEY',
    defaultValue: 'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjIxNTk4NWVjNmIzYzQ5Y2RhM2ZkYmQ5N2E4NDc1ZDlmIiwiaCI6Im11cm11cjY0In0=',
  );

  // ── Datos quemados del contrato ──────────────────────────────────────
  static const String vehicleId = 'AUTO-001';
  static const double deliveryLatitude = -0.2105;
  static const double deliveryLongitude = -78.4910;

  /// Posición en el mapa, escenario 1: cada 15 segundos.
  static const Duration positionInterval = Duration(seconds: 15);

  // ── Detección de frenazos ────────────────────────────────────────────
  /// Lectura (m/s², sin gravedad) a partir de la cual hay desaceleración fuerte.
  static const double brakeThreshold = 6.0;

  /// "Dura una fracción de segundo": entre 80 ms y 1 s sobre el umbral.
  static const Duration brakeMinDuration = Duration(milliseconds: 80);
  static const Duration brakeMaxDuration = Duration(milliseconds: 1000);

  /// Dos frenazos en menos de este tiempo = conducción peligrosa.
  static const Duration dangerWindow = Duration(minutes: 1);

  // ── Simulador ────────────────────────────────────────────────────────
  static const double sliderMax = 15.0;
  static const double simulatedBrakePeak = 9.0;
}
