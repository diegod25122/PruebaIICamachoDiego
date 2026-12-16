import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../cubit/driver_cubit.dart';
import '../cubit/driver_state.dart';

/// Frenazos registrados en esta sesión (sirve para la evidencia).
class BrakesCard extends StatelessWidget {
  const BrakesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverCubit, DriverState>(
      builder: (context, state) {
        final theme = Theme.of(context);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Icon(Icons.history),
                  const SizedBox(width: 8),
                  Text('Frenazos registrados', style: theme.textTheme.titleMedium),
                ]),
                const SizedBox(height: 8),
                if (state.brakeError != null)
                  Text(state.brakeError!,
                      style: TextStyle(color: theme.colorScheme.error)),
                if (state.recentBrakes.isEmpty)
                  const Text('Aún no se detectan frenazos.')
                else
                  ...state.recentBrakes.map((b) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(
                          b.isDangerous ? Icons.warning_amber : Icons.check_circle,
                          color: b.isDangerous
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                        title: Text(
                          '${formatTime(b.detectedAt)} · '
                          '${b.magnitude.toStringAsFixed(1)} m/s² · ${b.source.label}',
                        ),
                        subtitle: Text(
                          (b.isDangerous
                                  ? 'Conducción peligrosa: aviso enviado al supervisor'
                                  : 'Frenazo aislado: solo registrado') +
                              (b.position == null
                                  ? ' (sin posición)'
                                  : '\nPosición: ${b.position}'),
                        ),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }
}
