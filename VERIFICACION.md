# VERIFICACIÓN · Prueba II · Traslado de vehículos

**Estudiante:** Diego Camacho
**Dispositivos usados:** _(ej. conductor: RMO NX3, Android 13 · supervisor: modelo del segundo teléfono)_
**Fecha de la prueba:** _(dd/mm/2026)_

> En "Resultado" va solo **Cumple** o **No cumple** (con nota corta si hace falta). Reemplaza cada PENDIENTE después de probarlo.

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
|---------------|-----------|---------------|-----------|-----------|
| Selección de rol | Entrar con un rol | En la pantalla de inicio presioné "Entrar como conductor" y luego, desde el inicio, "Entrar como supervisor"; cada botón abrió la pantalla de su rol. | PENDIENTE | evidencias/01_inicio.png, evidencias/02_conductor.png, evidencias/03_supervisor.png |
| Selección de rol | Salir del rol | En la pantalla del conductor presioné Salir: volvió al inicio. Esperé 30 s y en Supabase (vehicle_positions) no se agregaron filas nuevas. | PENDIENTE | evidencias/04_salir_sin_posiciones.png |
| Detección de frenazos | Lectura del sensor | Sensor real: moví el teléfono y la lectura cambió con la etiqueta "Lectura REAL". Simulador: activé el modo simulado, moví el deslizador y la lectura cambió con la etiqueta "Lectura SIMULADA". | PENDIENTE | evidencias/05_lectura_real.png, evidencias/06_lectura_simulada.png |
| Detección de frenazos | Frenazo aislado | Simulado: presioné "Simular Frenazo" una vez (sin frenazos en el último minuto). Se guardó en brake_events con latitud/longitud e is_dangerous = false; el supervisor no recibió aviso. | PENDIENTE | evidencias/07_frenazo_aislado.png, evidencias/08_brake_events_aislado.png |
| Detección de frenazos | Conducción brusca | Simulado: presioné "Simular Frenazo" dos veces con unos 10 s de diferencia. El supervisor vio el aviso rojo y en el chat apareció el mensaje del sistema. | PENDIENTE | evidencias/09_aviso_supervisor.png, evidencias/10_chat_sistema.png |
| Detección de frenazos | Frenazos separados | Simulado: presioné "Simular Frenazo", esperé más de un minuto y lo presioné otra vez. El segundo quedó como "Frenazo aislado" y el supervisor no recibió aviso. | PENDIENTE | evidencias/11_frenazos_separados.png |
| Posición en el mapa | Seguimiento | Concedí el permiso de ubicación en el conductor y caminé con el teléfono. Cada 15 s se guardó una fila en vehicle_positions y el marcador azul se movió en el mapa del supervisor sin recargar, junto a la bandera roja del punto de entrega. | PENDIENTE | evidencias/12_mapa_supervisor.png, evidencias/13_vehicle_positions.png |
| Posición en el mapa | Permiso negado | Reinstalé la app (o quité el permiso en Ajustes), entré como conductor y negué el permiso. Se mostró el mensaje que explica para qué se necesita la ubicación y la app no se cerró. | PENDIENTE | evidencias/14_permiso_negado.png |
| Tiempo estimado de llegada | Consulta de la ruta | Con una posición guardada, abrí la pantalla del supervisor y luego presioné Actualizar. Se mostraron la distancia y el tiempo por carretera hasta el punto de entrega. | PENDIENTE | evidencias/15_tiempo_llegada.png |
| Tiempo estimado de llegada | Falla de la API | Activé el modo avión en el teléfono del supervisor y presioné Actualizar. Se mostró "No se pudo calcular el tiempo de llegada" con el botón Reintentar y la app no se cerró. | PENDIENTE | evidencias/16_falla_api.png |
| Chat | Mensajes en tiempo real | Con el chat abierto en dos teléfonos (conductor y supervisor), envié un mensaje desde cada uno; el otro lo vio aparecer sin recargar. | PENDIENTE | evidencias/17_chat_conductor.png, evidencias/18_chat_supervisor.png |
| Chat | Historial y mensajes del sistema | Cerré y volví a abrir el chat: aparecieron los mensajes anteriores en orden y los del sistema se vieron en ámbar con la etiqueta "Mensaje del sistema", distintos de los de las personas. | PENDIENTE | evidencias/19_chat_historial.png |
