import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

import '../../../../core/di/injector.dart';
import '../../../destinations/presentation/cubit/destinations_cubit.dart';
import '../cubit/route_planner_cubit.dart';
import '../widgets/destinations_carousel.dart';
import '../widgets/journey_search_section.dart';
import '../widgets/route_map_card.dart';
import '../widgets/route_results_section.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DestinationsCubit>(
          create: (_) => getIt<DestinationsCubit>()..loadCities(),
        ),
        BlocProvider<RoutePlannerCubit>(
          create: (_) => getIt<RoutePlannerCubit>()..loadConnections(),
        ),
      ],
      child: const _TripPlannerView(),
    );
  }
}

class _TripPlannerView extends StatelessWidget {
  const _TripPlannerView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<DestinationsCubit, DestinationsState>(
      listenWhen: (prev, curr) => prev.selectedCity != curr.selectedCity,
      listener: (context, state) {
        final selected = state.selectedCity;
        if (selected != null) {
          context.read<RoutePlannerCubit>().setDestinationCity(selected.name);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Account',
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
          title: Text(
            'TUI Mobility Hub',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh routes and destinations',
              onPressed: () {
                context.read<HealthCubit>().checkHealth();
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: BlocBuilder<RoutePlannerCubit, RoutePlannerState>(
          builder: (context, routeState) {
            if (routeState.status == RoutePlannerStatus.initial ||
                routeState.status == RoutePlannerStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (routeState.status == RoutePlannerStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        // routeState.errorMessage ??
                        'Failed to load route data.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<RoutePlannerCubit>().loadConnections(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (routeState.status == RoutePlannerStatus.empty) {
              return const Center(
                child: Text('No flight connections available.'),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  'Popular Destinations',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const ConnectedDestinationsCarousel(),
                const SizedBox(height: 20),
                Text(
                  'Plan Your Journey',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                JourneySearchSection(routeState: routeState),
                const SizedBox(height: 20),
                Text(
                  'Route Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                RouteResultsSection(routeState: routeState),
                const SizedBox(height: 16),
                RouteMapCard(route: routeState.route),
              ],
            );
          },
        ),
      ),
    );
  }
}
