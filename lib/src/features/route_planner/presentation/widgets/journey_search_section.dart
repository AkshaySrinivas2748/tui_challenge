import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../destinations/presentation/cubit/destinations_cubit.dart';
import '../cubit/route_planner_cubit.dart';

class JourneySearchSection extends StatelessWidget {
  const JourneySearchSection({super.key, required this.routeState});

  final RoutePlannerState routeState;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RoutePlannerCubit>();
    final cities = routeState.availableCities;

    final departureValue = cities.contains(routeState.departureCity)
        ? routeState.departureCity
        : null;
    final destinationValue = cities.contains(routeState.destinationCity)
        ? routeState.destinationCity
        : null;

    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('departure_city_dropdown'),
          initialValue: departureValue,
          decoration: const InputDecoration(
            labelText: 'Departure City',
            prefixIcon: Icon(Icons.near_me_outlined),
          ),
          items: cities
              .map(
                (city) =>
                    DropdownMenuItem<String>(value: city, child: Text(city)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              cubit.setDepartureCity(value);
            }
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          key: const ValueKey('destination_city_dropdown'),
          initialValue: destinationValue,
          decoration: const InputDecoration(
            labelText: 'Destination City',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          items: cities
              .map(
                (city) =>
                    DropdownMenuItem<String>(value: city, child: Text(city)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              cubit.setDestinationCity(value);
              final matchingCity = context
                  .read<DestinationsCubit>()
                  .state
                  .cities
                  .where((c) => c.name == value)
                  .firstOrNull;
              if (matchingCity != null) {
                context.read<DestinationsCubit>().selectDestination(
                  matchingCity,
                );
              }
            }
          },
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: cubit.searchCheapestRoute,
          child: const Text('Find Cheapest Route'),
        ),
      ],
    );
  }
}
