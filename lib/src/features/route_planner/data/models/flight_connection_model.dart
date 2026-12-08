import '../../../../core/models/geo_point.dart';
import '../../domain/entities/flight_connection.dart';

class FlightConnectionModel {
  const FlightConnectionModel({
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

  factory FlightConnectionModel.fromJson(Map<String, dynamic> json) {
    final departureCity = _readNonEmptyString(json, 'from');
    final destinationCity = _readNonEmptyString(json, 'to');
    final price = _readFiniteDouble(json, 'price');

    final coordinates = _readMap(json, 'coordinates');
    final depCoords = _readMap(coordinates, 'from');
    final destCoords = _readMap(coordinates, 'to');

    final departureCoordinates = GeoPoint(
      latitude: _readFiniteDouble(depCoords, 'lat'),
      longitude: _readFiniteDouble(depCoords, 'long'),
    );

    final destinationCoordinates = GeoPoint(
      latitude: _readFiniteDouble(destCoords, 'lat'),
      longitude: _readFiniteDouble(destCoords, 'long'),
    );

    return FlightConnectionModel(
      departureCity: departureCity,
      destinationCity: destinationCity,
      price: price,
      departureCoordinates: departureCoordinates,
      destinationCoordinates: destinationCoordinates,
    );
  }

  FlightConnection toEntity() {
    return FlightConnection(
      departureCity: departureCity,
      destinationCity: destinationCity,
      price: price,
      departureCoordinates: departureCoordinates,
      destinationCoordinates: destinationCoordinates,
    );
  }

  static Map<String, dynamic> _readMap(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! Map<String, dynamic>) {
      throw FormatException('Expected object for "$key" in flight connection.');
    }
    return value;
  }

  static String _readNonEmptyString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Expected non-empty string for "$key" in flight connection.',
      );
    }
    return value.trim();
  }

  static double _readFiniteDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! num) {
      throw FormatException(
        'Expected numeric value for "$key" in flight connection.',
      );
    }
    final result = value.toDouble();
    if (!result.isFinite) {
      throw FormatException(
        'Expected finite number for "$key" in flight connection.',
      );
    }
    return result;
  }
}
