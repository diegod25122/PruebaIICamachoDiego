# Prueba II · Traslado de vehículos

App Flutter para dos roles, **conductor** y **supervisor**, sin Supabase Auth (roles fijos en la app).

- El conductor comparte su posición cada 15 s y el acelerómetro detecta frenazos bruscos.
- Un frenazo aislado solo se registra; dos en menos de un minuto avisan al supervisor y publican un mensaje del sistema en el chat.
- El supervisor ve el vehículo en el mapa junto al punto de entrega (-0.2105, -78.4910), la distancia y el tiempo por carretera, y conversa por chat en tiempo real.

## Tecnologías

| Necesidad | Elección | Motivo |
|---|---|---|
| Base de datos y chat en tiempo real | Supabase (PostgreSQL + Realtime) | Lo pide el contrato |
| Mapa | flutter_map + OpenStreetMap | Sin clave, sin facturación |
| Rutas (distancia y tiempo) | OpenRouteService, con OSRM de respaldo | ORS: clave gratuita, sin tarjeta, 2000 rutas/día. OSRM: sin clave, pero es un servidor de demostración |
| Acelerómetro | sensors_plus (`userAccelerometer`, sin gravedad) | Quieto ≈ 0 m/s², como pide el contrato |
| GPS | geolocator | Permiso y posición actual |
| HTTP | Dio | Peticiones a la API de rutas |
| Estado | flutter_bloc (Cubit) | La interfaz solo habla con el cubit |
| Inyección | get_it | Arma todas las dependencias en un solo lugar |

## Arquitectura

Clean Architecture por funcionalidad:

```
lib/
  core/            config (datos quemados), di (get_it), utils
  features/
    sensor/        acelerómetro real + simulador, detector de frenazos
    tracking/      GPS (geolocator) y posiciones (Supabase)
    brakes/        regla de conducción peligrosa y caso de uso RegisterBrake
    route/         OpenRouteService y OSRM
    chat/          mensajes (Supabase Realtime)
    driver/        pantalla del conductor
    supervisor/    pantalla del supervisor (mapa, tiempo de llegada, aviso)
    home/          selección de rol
```

`presentation` (pantallas + cubits) → `domain` (entidades, interfaces, reglas) ← `data` (sensors_plus, geolocator, Supabase, Dio). La interfaz nunca accede directamente al sensor, a Supabase ni a la API de rutas.

## Detección de frenazos

- **Lectura:** magnitud de `userAccelerometer` = √(x² + y² + z²) en m/s².
- **Frenazo:** la lectura supera **6 m/s²** y vuelve a bajar en **80 ms a 1 s** ("una fracción de segundo").
- **Conducción peligrosa:** un frenazo **antes de que pase un minuto** desde el anterior.
- Los valores están en `lib/core/config/app_config.dart`.

## Simulador

En la pantalla del conductor, la misma tarjeta sirve para las dos fuentes:

- Un interruptor **Modo simulado** cambia entre el sensor real y el simulador.
- El deslizador varía la lectura simulada (0–15 m/s²).
- **Simular Frenazo** produce el evento completo (pico de 9 m/s² durante 0.4 s) por el mismo detector.
- La etiqueta **Lectura REAL / Lectura SIMULADA** siempre está visible.

## Puesta en marcha

Ver los pasos en la respuesta del asistente o abajo:

1. `flutter create --org com.esfot --project-name traslado_vehiculos --platforms android .`
2. Copiar encima `pubspec.yaml`, `lib/`, `test/`, `supabase/`, `evidencias/`, `README.md` y `VERIFICACION.md`.
3. Ejecutar `supabase/schema.sql` en el SQL Editor de Supabase.
4. Pegar la URL, la Publishable key y (opcional) la clave de ORS en `lib/core/config/app_config.dart`.
5. Agregar los permisos al `AndroidManifest.xml` (INTERNET y ubicación).
6. `flutter pub get`, `flutter analyze`, `flutter test`.
7. `flutter build apk --release` y copiar el APK como `Camacho_Diego_B.apk`.
