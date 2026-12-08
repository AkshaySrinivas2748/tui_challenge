import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entities/trip_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/find_cheapest_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/get_flight_connections.dart';

part 'route_planner_state.dart';

class RoutePlannerCubit extends Cubit<RoutePlannerState> {
  RoutePlannerCubit(this._getFlightConnections, this._findCheapestRoute)
    : super(const RoutePlannerState());

  final GetFlightConnections _getFlightConnections;
  final FindCheapestRoute _findCheapestRoute;

  Future<void> loadConnections() async {
    emit(state.copyWith(status: RoutePlannerStatus.loading, clearError: true));
    final result = await _getFlightConnections();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoutePlannerStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (connections) {
        if (connections.isEmpty) {
          emit(
            state.copyWith(
              status: RoutePlannerStatus.empty,
              connections: const [],
              availableCities: const [],
              clearRoute: true,
            ),
          );
          return;
        }

        final citySet = <String>{};
        for (final conn in connections) {
          citySet.add(conn.departureCity);
          citySet.add(conn.destinationCity);
        }
        final sortedCities = citySet.toList()..sort();

        emit(
          state.copyWith(
            status: RoutePlannerStatus.ready,
            connections: connections,
            availableCities: sortedCities,
          ),
        );
      },
    );
  }

  void setDepartureCity(String city) {
    _selectCity(departureCity: city);
  }

  void setDestinationCity(String city) {
    _selectCity(destinationCity: city);
  }

  void _selectCity({String? departureCity, String? destinationCity}) {
    emit(
      state.copyWith(
        departureCity: departureCity,
        destinationCity: destinationCity,
        clearRoute: true,
        clearError: true,
        status: state.connections.isEmpty
            ? state.status
            : RoutePlannerStatus.ready,
      ),
    );
  }

  void searchCheapestRoute() {
    if (state.connections.isEmpty) {
      emit(state.copyWith(status: RoutePlannerStatus.empty, clearRoute: true));
      return;
    }

    final found = _findCheapestRoute(
      departureCity: state.departureCity,
      destinationCity: state.destinationCity,
      connections: state.connections,
    );

    if (found == null) {
      emit(
        state.copyWith(
          status: RoutePlannerStatus.noRouteFound,
          clearRoute: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: RoutePlannerStatus.routeFound,
        route: found,
        clearError: true,
      ),
    );
  }
}
