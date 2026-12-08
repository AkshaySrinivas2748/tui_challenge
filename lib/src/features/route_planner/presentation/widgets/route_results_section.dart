import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/cubit/route_planner_cubit.dart';

import '../../domain/entities/route_leg.dart';
import '../../domain/entities/trip_route.dart';

class RouteResultsSection extends StatelessWidget {
  const RouteResultsSection({super.key, required this.routeState});

  final RoutePlannerState routeState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (routeState.status == RoutePlannerStatus.noRouteFound) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No route found between ${routeState.departureCity.isEmpty ? "origin" : routeState.departureCity} '
            'and ${routeState.destinationCity.isEmpty ? "destination" : routeState.destinationCity}.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    final TripRoute? route = routeState.route;
    if (route == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Select departure and destination cities, then tap Find Cheapest Route.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              '\$${route.totalPrice.toStringAsFixed(0)}',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            Text(
              'Total Price',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 22),
            if (route.legs.isEmpty)
              Text(
                'Already at ${route.destinationCity}.',
                style: theme.textTheme.bodyMedium,
              )
            else
              for (var i = 0; i < route.legs.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Icon(Icons.flight_rounded, size: 18),
                  ),
                _RouteLegTile(legIndex: i + 1, leg: route.legs[i]),
              ],
          ],
        ),
      ),
    );
  }
}

class _RouteLegTile extends StatelessWidget {
  const _RouteLegTile({required this.legIndex, required this.leg});

  final int legIndex;
  final RouteLeg leg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colors.primaryContainer,
            child: Text(
              '$legIndex',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Leg $legIndex: ${leg.departureCity} → ${leg.destinationCity}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '(${leg.departureCoordinates.latitude.toStringAsFixed(2)}, '
                  '${leg.departureCoordinates.longitude.toStringAsFixed(2)}) → '
                  '(${leg.destinationCoordinates.latitude.toStringAsFixed(2)}, '
                  '${leg.destinationCoordinates.longitude.toStringAsFixed(2)})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Price',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                '\$${leg.price.toStringAsFixed(0)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
