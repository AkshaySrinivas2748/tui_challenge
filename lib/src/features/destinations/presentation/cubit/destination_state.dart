part of 'destinations_cubit.dart';

enum DestinationsStatus { initial, loading, loaded, empty, error }

@immutable
class DestinationsState {
  const DestinationsState({
    this.status = DestinationsStatus.initial,
    this.cities = const [],
    this.selectedCity,
    this.errorMessage,
  });

  final DestinationsStatus status;
  final List<DestinationCity> cities;
  final DestinationCity? selectedCity;
  final String? errorMessage;

  DestinationsState copyWith({
    DestinationsStatus? status,
    List<DestinationCity>? cities,
    DestinationCity? selectedCity,
    bool clearSelectedCity = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DestinationsState(
      status: status ?? this.status,
      cities: cities ?? this.cities,
      selectedCity: clearSelectedCity
          ? null
          : (selectedCity ?? this.selectedCity),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DestinationsState &&
        other.status == status &&
        listEquals(other.cities, cities) &&
        other.selectedCity == selectedCity &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode =>
      Object.hash(status, Object.hashAll(cities), selectedCity, errorMessage);
}
