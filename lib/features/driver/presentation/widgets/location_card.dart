import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../cubit/driver_cubit.dart';
import '../cubit/driver_state.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({super.key});

  static const String _whyMessage =
      'La aplicación necesita tu ubicación para que el supervisor vea el '
      'vehículo en el mapa, calcule cuánto falta para llegar al punto de '
      'entrega y para guardar dónde ocurre cada frenazo.';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverCubit, DriverState>(
      builder: (context, state) {
        final cubit = context.read<DriverCubit>();
        final theme = Theme.of(context);

        Widget body = const SizedBox.shrink();
        switch (state.permission) {
          case null:
            body = const Row(children: [
              SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 12),
              Text('Solicitando permiso de ubicación…'),
            ]);
          case LocationPermissionResult.granted:
            body = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Compartiendo la posición cada 15 segundos.'),
                const SizedBox(height: 4),
                Text(state.lastSentAt == null
                    ? 'Enviando la primera posición…'
                    : 'Última enviada: ${formatTime(state.lastSentAt!)}'),
                if (state.lastPosition != null)
                  Text('Coordenadas: ${state.lastPosition!.point}'),
                if (state.positionError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(state.positionError!,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ),
              ],
            );
          case LocationPermissionResult.serviceDisabled:
            body = _PermissionMessage(
              message: 'El GPS del teléfono está apagado. $_whyMessage',
              primaryLabel: 'Activar GPS',
              onPrimary: cubit.openSettings,
              onRetry: cubit.requestLocation,
            );
          case LocationPermissionResult.deniedForever:
            body = _PermissionMessage(
              message: '$_whyMessage Concede el permiso desde los ajustes.',
              primaryLabel: 'Abrir ajustes',
              onPrimary: cubit.openSettings,
              onRetry: cubit.requestLocation,
            );
          case LocationPermissionResult.denied:
            body = _PermissionMessage(
              message: _whyMessage,
              primaryLabel: 'Conceder permiso',
              onPrimary: cubit.requestLocation,
            );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Icon(Icons.location_on_outlined),
                  const SizedBox(width: 8),
                  Text('Ubicación', style: theme.textTheme.titleMedium),
                ]),
                const SizedBox(height: 12),
                body,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PermissionMessage extends StatelessWidget {
  const _PermissionMessage({
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.onRetry,
  });

  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.amber.shade900),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Ya lo activé')),
      ],
    );
  }
}
