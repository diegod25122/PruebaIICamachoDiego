import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../cubit/driver_cubit.dart';
import '../cubit/driver_state.dart';

/// Lectura del acelerómetro + simulador. Es la misma tarjeta para el
/// sensor real y el simulado: solo cambia la fuente.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverCubit, DriverState>(
      builder: (context, state) {
        final cubit = context.read<DriverCubit>();
        final theme = Theme.of(context);
        final overThreshold = state.reading >= AppConfig.brakeThreshold;
        final sourceColor =
            state.isSimulated ? Colors.orange.shade700 : Colors.green.shade700;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.speed),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Acelerómetro', style: theme.textTheme.titleMedium),
                    ),
                    // Indicación permanente de la fuente.
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: sourceColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Lectura ${state.source.label}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${state.reading.toStringAsFixed(2)} m/s²',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: overThreshold ? Colors.red.shade700 : null,
                  ),
                ),
                Text(
                  'Frenazo: más de ${AppConfig.brakeThreshold.toStringAsFixed(0)} m/s² '
                  'durante menos de 1 s',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                if (state.sensorError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.sensorError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo simulado'),
                  subtitle: Text(state.isSimulated
                      ? 'Usando el simulador del sensor'
                      : 'Usando el sensor real del teléfono'),
                  value: state.isSimulated,
                  onChanged: cubit.setSimulated,
                ),
                Text('Lectura simulada: '
                    '${state.simulatedValue.toStringAsFixed(1)} m/s²'),
                Slider(
                  value: state.simulatedValue.clamp(0, AppConfig.sliderMax).toDouble(),
                  min: 0,
                  max: AppConfig.sliderMax,
                  divisions: 30,
                  label: state.simulatedValue.toStringAsFixed(1),
                  onChanged: state.isSimulated ? cubit.setSimulatedValue : null,
                ),
                FilledButton.icon(
                  onPressed: state.isSimulated ? cubit.simulateBrake : null,
                  icon: const Icon(Icons.car_crash),
                  label: const Text('Simular Frenazo'),
                ),
                if (!state.isSimulated)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Activa el modo simulado para usar el deslizador y el botón.',
                      textAlign: TextAlign.center,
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
