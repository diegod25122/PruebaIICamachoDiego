import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../cubit/supervisor_cubit.dart';
import '../widgets/alert_banner.dart';
import '../widgets/eta_card.dart';
import '../widgets/vehicle_map.dart';

class SupervisorPage extends StatelessWidget {
  const SupervisorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SupervisorCubit>(
      create: (_) => getIt<SupervisorCubit>()..start(),
      child: const _SupervisorView(),
    );
  }
}

class _SupervisorView extends StatelessWidget {
  const _SupervisorView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupervisorCubit, SupervisorState>(
      listenWhen: (prev, curr) =>
          curr.alert != null && !identical(prev.alert, curr.alert),
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            'Conducción peligrosa: dos frenazos en menos de un minuto '
            '(${formatTime(state.alert!.detectedAt)})',
          ),
        ));
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Supervisor'),
          actions: [
            IconButton(
              tooltip: 'Chat',
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ChatPage(sender: MessageSender.supervisor),
              )),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.logout),
              label: const Text('Salir'),
            ),
          ],
        ),
        body: BlocBuilder<SupervisorCubit, SupervisorState>(
          builder: (context, state) {
            return Column(
              children: [
                if (state.alert != null)
                  AlertBanner(
                    alert: state.alert!,
                    onDismiss: context.read<SupervisorCubit>().dismissAlert,
                  ),
                const EtaCard(),
                Expanded(child: VehicleMap(position: state.position)),
              ],
            );
          },
        ),
      ),
    );
  }
}
