import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../cubit/driver_cubit.dart';
import '../widgets/brakes_card.dart';
import '../widgets/location_card.dart';
import '../widgets/sensor_card.dart';

class DriverPage extends StatelessWidget {
  const DriverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DriverCubit>(
      create: (_) => getIt<DriverCubit>()..start(),
      child: const _DriverView(),
    );
  }
}

class _DriverView extends StatelessWidget {
  const _DriverView();

  Future<void> _exit(BuildContext context) async {
    await context.read<DriverCubit>().stop();
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Conductor'),
        actions: [
          IconButton(
            tooltip: 'Chat',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const ChatPage(sender: MessageSender.driver),
            )),
          ),
          TextButton.icon(
            onPressed: () => _exit(context),
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
          ),
        ],
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SensorCard(),
              SizedBox(height: 12),
              LocationCard(),
              SizedBox(height: 12),
              BrakesCard(),
            ],
          ),
        ),
      ),
    );
  }
}
