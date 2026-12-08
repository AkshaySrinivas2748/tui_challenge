part of 'route_planner_cubit.dart';

enum RoutePlannerStatus {
  initial,
  loading,
  ready,
  routeFound,
  noRouteFound,
  empty,
  error,
}

@immutable
class RoutePlannerState {
  const RoutePlannerState({
    this.status = RoutePlannerStatus.initial,
    this.connections = const [],
    this.availableCities = const [],
    this.departureCity = '',
    this.destinationCity = '',
    this.route,
    this.errorMessage,
  });

  final RoutePlannerStatus status;
  final List<FlightConnection> connections;
  final List<String> availableCities;
  final String departureCity;
  final String destinationCity;
  final TripRoute? route;
  final String? errorMessage;

  RoutePlannerState copyWith({
    RoutePlannerStatus? status,
    List<FlightConnection>? connections,
    List<String>? availableCities,
    String? departureCity,
    String? destinationCity,
    TripRoute? route,
    bool clearRoute = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoutePlannerState(
      status: status ?? this.status,
      connections: connections ?? this.connections,
      availableCities: availableCities ?? this.availableCities,
      departureCity: departureCity ?? this.departureCity,
      destinationCity: destinationCity ?? this.destinationCity,
      route: clearRoute ? null : (route ?? this.route),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RoutePlannerState &&
        other.status == status &&
        listEquals(other.connections, connections) &&
        listEquals(other.availableCities, availableCities) &&
        other.departureCity == departureCity &&
        other.destinationCity == destinationCity &&
        other.route == route &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
    status,
    Object.hashAll(connections),
    Object.hashAll(availableCities),
    departureCity,
    destinationCity,
    route,
    errorMessage,
  );
}
