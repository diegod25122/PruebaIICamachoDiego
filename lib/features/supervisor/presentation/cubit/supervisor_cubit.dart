import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/geo_point.dart';
import '../../../brakes/domain/entities/brake_event.dart';
import '../../../brakes/domain/repositories/brake_event_repository.dart';
import '../../../route/domain/entities/route_estimate.dart';
import '../../../route/domain/repositories/route_repository.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../../tracking/domain/repositories/location_repositories.dart';

enum EtaStatus { loading, loaded, error, noPosition }

const Object _unset = Object();

class SupervisorState {
  const SupervisorState({
    this.position,
    this.etaStatus = EtaStatus.loading,
    this.estimate,
    this.alert,
  });

  final VehiclePosition? position;
  final EtaStatus etaStatus;
  final RouteEstimate? estimate;

  /// Último aviso de conducción peligrosa (null = sin aviso visible).
  final BrakeEvent? alert;

  SupervisorState copyWith({
    Object? position = _unset,
    EtaStatus? etaStatus,
    Object? estimate = _unset,
    Object? alert = _unset,
  }) {
    return SupervisorState(
      position: identical(position, _unset)
          ? this.position
          : position as VehiclePosition?,
      etaStatus: etaStatus ?? this.etaStatus,
      estimate:
          identical(estimate, _unset) ? this.estimate : estimate as RouteEstimate?,
      alert: identical(alert, _unset) ? this.alert : alert as BrakeEvent?,
    );
  }
}

class SupervisorCubit extends Cubit<SupervisorState> {
  SupervisorCubit({
    required this._positions,
    required this._routes,
    required this._brakes,
  })  : super(const SupervisorState());

  final PositionRepository _positions;
  final RouteRepository _routes;
  final BrakeEventRepository _brakes;

  StreamSubscription<VehiclePosition?>? _positionSub;
  StreamSubscription<BrakeEvent>? _alertSub;

  static const GeoPoint delivery =
      GeoPoint(AppConfig.deliveryLatitude, AppConfig.deliveryLongitude);

  Future<void> start() async {
    // Posición en el mapa, escenario 1: el marcador se mueve por Realtime.
    _positionSub = _positions.watchLatest().listen(
      (position) {
        if (position != null) _safeEmit(state.copyWith(position: position));
      },
      onError: (Object e) => debugPrint('[SUPERVISOR] posiciones: $e'),
    );

    // Detección de frenazos, escenario 3: aviso en la pantalla.
    _alertSub = _brakes.watchDangerous().listen(
      (event) => _safeEmit(state.copyWith(alert: event)),
      onError: (Object e) => debugPrint('[SUPERVISOR] alertas: $e'),
    );

    // Tiempo de llegada, escenario 1: al abrir la pantalla.
    await refreshEta();
  }

  /// Botón Actualizar / Reintentar.
  Future<void> refreshEta() async {
    _safeEmit(state.copyWith(etaStatus: EtaStatus.loading));

    var position = state.position;
    try {
      position = await _positions.latest() ?? position;
    } catch (e) {
      debugPrint('[SUPERVISOR] última posición: $e');
    }

    if (position == null) {
      _safeEmit(state.copyWith(etaStatus: EtaStatus.noPosition));
      return;
    }
    _safeEmit(state.copyWith(position: position));

    try {
      final estimate =
          await _routes.estimate(from: position.point, to: delivery);
      _safeEmit(state.copyWith(etaStatus: EtaStatus.loaded, estimate: estimate));
    } catch (e) {
      debugPrint('[SUPERVISOR] ruta: $e');
      _safeEmit(state.copyWith(etaStatus: EtaStatus.error, estimate: null));
    }
  }

  void dismissAlert() => _safeEmit(state.copyWith(alert: null));

  void _safeEmit(SupervisorState s) {
    if (!isClosed) emit(s);
  }

  @override
  Future<void> close() async {
    await _positionSub?.cancel();
    await _alertSub?.cancel();
    return super.close();
  }
}
