import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/check_server_health.dart';

part 'health_state.dart';

class HealthCubit extends Cubit<HealthState> {
  HealthCubit(this._checkServerHealth) : super(const HealthState());

  final CheckServerHealth _checkServerHealth;

  Future<void> checkHealth() async {
    emit(state.copyWith(status: HealthStatus.checking));
    final result = await _checkServerHealth();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: HealthStatus.unhealthy,
          errorMessage: failure.message,
        ),
      ),
      (healthy) => emit(
        state.copyWith(
          status: healthy ? HealthStatus.healthy : HealthStatus.unhealthy,
          errorMessage: null,
        ),
      ),
    );
  }
}
