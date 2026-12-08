import 'package:flutter/foundation.dart';

import 'route_leg.dart';

@immutable
class TripRoute {
  const TripRoute({
    required this.departureCity,
    required this.destinationCity,
    required this.legs,
    required this.totalPrice,
  });

  final String departureCity;
  final String destinationCity;
  final List<RouteLeg> legs;
  final double totalPrice;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripRoute &&
        other.departureCity == departureCity &&
        other.destinationCity == destinationCity &&
        listEquals(other.legs, legs) &&
        other.totalPrice == totalPrice;
  }

  @override
  int get hashCode => Object.hash(
    departureCity,
    destinationCity,
    Object.hashAll(legs),
    totalPrice,
  );
}
