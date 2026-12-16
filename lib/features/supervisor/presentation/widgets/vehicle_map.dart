import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';

/// Mapa con OpenStreetMap (flutter_map): marcador del vehículo que se mueve
/// sin recargar la pantalla y marcador fijo del punto de entrega.
class VehicleMap extends StatefulWidget {
  const VehicleMap({super.key, required this.position});

  final VehiclePosition? position;

  @override
  State<VehicleMap> createState() => _VehicleMapState();
}

class _VehicleMapState extends State<VehicleMap> {
  final MapController _controller = MapController();
  bool _centeredOnVehicle = false;

  static final LatLng _delivery =
      LatLng(AppConfig.deliveryLatitude, AppConfig.deliveryLongitude);

  LatLng? get _vehicle => widget.position == null
      ? null
      : LatLng(widget.position!.point.latitude, widget.position!.point.longitude);

  @override
  void didUpdateWidget(covariant VehicleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // La primera vez que llega una posición, centra el mapa en el vehículo.
    final vehicle = _vehicle;
    if (!_centeredOnVehicle && vehicle != null) {
      _centeredOnVehicle = true;
      _moveTo(vehicle);
    }
  }

  void _moveTo(LatLng point) {
    try {
      _controller.move(point, 15);
    } catch (_) {
      // El mapa aún no terminó de construirse.
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = _vehicle;
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: vehicle ?? _delivery,
            initialZoom: 14,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.esfot.traslado_vehiculos',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _delivery,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.flag, color: Colors.red, size: 44),
                ),
                if (vehicle != null)
                  Marker(
                    point: vehicle,
                    width: 48,
                    height: 48,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(Icons.directions_car,
                          color: Colors.white, size: 26),
                    ),
                  ),
              ],
            ),
          ],
        ),
        // Leyenda
        Positioned(
          left: 8,
          top: 8,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.directions_car, color: Colors.blue.shade700, size: 18),
                    const SizedBox(width: 4),
                    const Text('Vehículo'),
                  ]),
                  const Row(children: [
                    Icon(Icons.flag, color: Colors.red, size: 18),
                    SizedBox(width: 4),
                    Text('Punto de entrega'),
                  ]),
                ],
              ),
            ),
          ),
        ),
        // Centrar en el vehículo / en el punto de entrega
        Positioned(
          right: 12,
          bottom: 28,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'center-vehicle',
                tooltip: 'Centrar en el vehículo',
                onPressed: vehicle == null ? null : () => _moveTo(vehicle),
                child: const Icon(Icons.directions_car),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'center-delivery',
                tooltip: 'Centrar en el punto de entrega',
                onPressed: () => _moveTo(_delivery),
                child: const Icon(Icons.flag),
              ),
            ],
          ),
        ),
        // Atribución obligatoria de OpenStreetMap
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: Colors.white70,
            padding: const EdgeInsets.all(2),
            child: const Text(
              '© OpenStreetMap contributors',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
