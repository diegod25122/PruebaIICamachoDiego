import 'package:material_ui/material_ui.dart';

import '../../driver/presentation/pages/driver_page.dart';
import '../../supervisor/presentation/pages/supervisor_page.dart';

/// Pantalla de inicio: selección de rol (sin Supabase Auth).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.local_shipping, size: 80, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Traslado de vehículos',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Elige tu rol para continuar',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const DriverPage()),
                ),
                icon: const Icon(Icons.directions_car),
                label: const Text('Entrar como conductor'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SupervisorPage()),
                ),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Entrar como supervisor'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
