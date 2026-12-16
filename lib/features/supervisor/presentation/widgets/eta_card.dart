import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../cubit/supervisor_cubit.dart';

/// Tarjeta de tiempo estimado de llegada al punto de entrega.
class EtaCard extends StatelessWidget {
  const EtaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisorCubit, SupervisorState>(
      builder: (context, state) {
        final cubit = context.read<SupervisorCubit>();
        final theme = Theme.of(context);

        Widget content = const SizedBox.shrink();
        switch (state.etaStatus) {
          case EtaStatus.loading:
            content = const Row(children: [
              SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 12),
              Text('Calculando la ruta…'),
            ]);
          case EtaStatus.loaded:
            final e = state.estimate!;
            content = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: _Metric(
                      icon: Icons.route,
                      label: 'Distancia',
                      value: formatDistance(e.distanceMeters),
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      icon: Icons.schedule,
                      label: 'Tiempo',
                      value: formatDuration(e.durationSeconds),
                    ),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('Por carretera · ${e.provider}',
                    style: theme.textTheme.bodySmall),
              ],
            );
          case EtaStatus.error:
            content = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'No se pudo calcular el tiempo de llegada',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: cubit.refreshEta,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            );
          case EtaStatus.noPosition:
            content = const Text(
                'Aún no hay una posición del vehículo. Abre la pantalla del '
                'conductor y presiona Actualizar.');
        }

        return Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Expanded(
                    child: Text('Tiempo estimado de llegada',
                        style: theme.textTheme.titleMedium),
                  ),
                  TextButton.icon(
                    onPressed: state.etaStatus == EtaStatus.loading
                        ? null
                        : cubit.refreshEta,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ]),
                content,
                if (state.position != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Última posición del vehículo: '
                      '${formatTime(state.position!.recordedAt)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(children: [
      Icon(icon, color: theme.colorScheme.primary),
      const SizedBox(width: 8),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    ]);
  }
}
