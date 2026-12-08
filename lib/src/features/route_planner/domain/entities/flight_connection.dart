import 'package:flutter/foundation.dart';
import 'package:tui_mobility_hub/src/core/models/geo_point.dart';

@immutable
class FlightConnection {
  const FlightConnection({
    required this.departureCity,
    required this.destinationCity,
    required this.price,
    required this.departureCoordinates,
    required this.destinationCoordinates,
  });

  final String departureCity;
  final String destinationCity;
  final double price;
  final GeoPoint departureCoordinates;
  final GeoPoint destinationCoordinates;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FlightConnection &&
        other.departureCity == departureCity &&
        other.destinationCity == destinationCity &&
        other.price == price &&
        other.departureCoordinates == departureCoordinates &&
        other.destinationCoordinates == destinationCoordinates;
  }

  @override
  int get hashCode => Object.hash(
    departureCity,
    destinationCity,
    price,
    departureCoordinates,
    destinationCoordinates,
  );
}
