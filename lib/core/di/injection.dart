import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../../features/brakes/data/repositories/supabase_brake_event_repository.dart';
import '../../features/brakes/domain/repositories/brake_event_repository.dart';
import '../../features/brakes/domain/services/dangerous_driving_policy.dart';
import '../../features/brakes/domain/usecases/register_brake.dart';
import '../../features/chat/data/repositories/supabase_chat_repository.dart';
import '../../features/chat/domain/entities/chat_message.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/cubit/chat_cubit.dart';
import '../../features/driver/presentation/cubit/driver_cubit.dart';
import '../../features/route/data/datasources/route_datasources.dart';
import '../../features/route/data/repositories/route_repository_impl.dart';
import '../../features/route/domain/repositories/route_repository.dart';
import '../../features/sensor/data/datasources/real_accelerometer_datasource.dart';
import '../../features/sensor/data/datasources/simulated_accelerometer_datasource.dart';
import '../../features/sensor/data/repositories/accelerometer_repository_impl.dart';
import '../../features/sensor/domain/repositories/accelerometer_repository.dart';
import '../../features/sensor/domain/services/brake_detector.dart';
import '../../features/supervisor/presentation/cubit/supervisor_cubit.dart';
import '../../features/tracking/data/repositories/geolocator_location_repository.dart';
import '../../features/tracking/data/repositories/supabase_position_repository.dart';
import '../../features/tracking/domain/repositories/location_repositories.dart';

final GetIt getIt = GetIt.instance;

/// Aquí se arma todo: la interfaz solo recibe cubits, nunca el sensor,
/// Supabase ni la API de rutas.
void configureDependencies() {
  getIt
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'User-Agent': 'traslado_vehiculos/1.0 (ESFOT-EPN)'},
        ),
      ),
    )
    // Repositorios
    ..registerLazySingleton<PositionRepository>(
      () => SupabasePositionRepository(getIt()),
    )
    ..registerLazySingleton<BrakeEventRepository>(
      () => SupabaseBrakeEventRepository(getIt()),
    )
    ..registerLazySingleton<ChatRepository>(
      () => SupabaseChatRepository(getIt()),
    )
    ..registerLazySingleton<LocationRepository>(
      () => GeolocatorLocationRepository(),
    )
    ..registerLazySingleton<RouteRepository>(
      () => RouteRepositoryImpl([
        if (AppConfig.orsApiKey.isNotEmpty) ...[
          OrsRouteDataSource(
            getIt(),
            AppConfig.orsApiKey,
            baseUrl: 'https://api.heigit.org/openrouteservice',
          ),
          OrsRouteDataSource(
            getIt(),
            AppConfig.orsApiKey,
            baseUrl: 'https://api.openrouteservice.org',
          ),
        ],
        OsrmRouteDataSource(getIt()),
      ]),
    )
    ..registerFactory<AccelerometerRepository>(
      () => AccelerometerRepositoryImpl(
        RealAccelerometerDataSource(),
        SimulatedAccelerometerDataSource(),
      ),
    )
    // Cubits (uno nuevo cada vez que se abre la pantalla)
    ..registerFactory<DriverCubit>(
      () => DriverCubit(
        sensor: getIt(),
        location: getIt(),
        positions: getIt(),
        registerBrake: RegisterBrake(
          getIt(),
          getIt(),
          const DangerousDrivingPolicy(window: AppConfig.dangerWindow),
        ),
        detector: BrakeDetector(
          threshold: AppConfig.brakeThreshold,
          minDuration: AppConfig.brakeMinDuration,
          maxDuration: AppConfig.brakeMaxDuration,
        ),
      ),
    )
    ..registerFactory<SupervisorCubit>(
      () =>
          SupervisorCubit(positions: getIt(), routes: getIt(), brakes: getIt()),
    )
    ..registerFactoryParam<ChatCubit, MessageSender, void>(
      (sender, _) => ChatCubit(getIt(), sender),
    );
}
