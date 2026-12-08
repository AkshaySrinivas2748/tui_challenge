import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/destination_city.dart';
import '../../domain/usecases/get_destination_cities.dart';

part 'destination_state.dart';

class DestinationsCubit extends Cubit<DestinationsState> {
  DestinationsCubit(this._getDestinationCities)
    : super(const DestinationsState());

  final GetDestinationCities _getDestinationCities;

  Future<void> loadCities() async {
    emit(state.copyWith(status: DestinationsStatus.loading, clearError: true));
    final result = await _getDestinationCities();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DestinationsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (cities) {
        if (cities.isEmpty) {
          emit(
            state.copyWith(
              status: DestinationsStatus.empty,
              cities: const [],
              clearSelectedCity: true,
            ),
          );
          return;
        }

        final matchingCity = state.selectedCity == null
            ? null
            : cities.cast<DestinationCity?>().firstWhere(
                (c) => c!.name == state.selectedCity!.name,
                orElse: () => null,
              );

        emit(
          state.copyWith(
            status: DestinationsStatus.loaded,
            cities: cities,
            selectedCity: matchingCity,
            clearSelectedCity: matchingCity == null,
          ),
        );
      },
    );
  }

  void selectDestination(DestinationCity? city) {
    if (city == null) {
      emit(state.copyWith(clearSelectedCity: true));
      return;
    }
    emit(state.copyWith(selectedCity: city));
  }

  void clearSelection() {
    emit(state.copyWith(clearSelectedCity: true));
  }
}
