import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../../../brakes/domain/entities/brake_event.dart';

/// Aviso de conducción peligrosa en la pantalla del supervisor.
class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key, required this.alert, required this.onDismiss});

  final BrakeEvent alert;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.red.shade700,
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Conducción peligrosa',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Dos frenazos en menos de un minuto · '
                  '${formatTime(alert.detectedAt)}'
                  '${alert.position == null ? '' : '\nPosición: ${alert.position}'}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cerrar aviso',
            onPressed: onDismiss,
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
