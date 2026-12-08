import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../destinations/domain/entities/destination_city.dart';
import '../../../destinations/presentation/cubit/destinations_cubit.dart';

class ConnectedDestinationsCarousel extends StatelessWidget {
  const ConnectedDestinationsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<DestinationsCubit, DestinationsState>(
      builder: (context, state) {
        if (state.status == DestinationsStatus.loading) {
          return const SizedBox(
            height: 126,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == DestinationsStatus.error) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                state.errorMessage ?? 'Unable to load destinations.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          );
        }

        if (state.cities.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No popular destinations available.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          );
        }

        return SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.cities.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final DestinationCity city = state.cities[index];
              final isSelected = state.selectedCity?.name == city.name;

              return Semantics(
                button: true,
                selected: isSelected,
                label: city.name,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      context.read<DestinationsCubit>().selectDestination(city),
                  child: Container(
                    width: 108,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? colors.primary : theme.dividerColor,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: _CityArtwork(source: city.imageUrl),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CityArtwork extends StatelessWidget {
  const _CityArtwork({required this.source}) : cityName = null;

  final String source;
  final String? cityName;

  bool get _isNetworkUrl =>
      source.startsWith('http://') || source.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final label = cityName != null && cityName!.isNotEmpty
        ? '$cityName destination illustration'
        : 'Destination illustration';

    if (source.trim().isEmpty) {
      return _FallbackArtwork(label: label);
    }

    if (_isNetworkUrl) {
      return SvgPicture.network(
        source,
        semanticsLabel: label,
        fit: BoxFit.cover,
        width: double.infinity,
        placeholderBuilder: (_) => const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorBuilder: (_, _, _) => _FallbackArtwork(label: label),
      );
    }

    return SvgPicture.string(
      source,
      semanticsLabel: label,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholderBuilder: (_) => _FallbackArtwork(label: label),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  const _FallbackArtwork({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.flight_takeoff_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
