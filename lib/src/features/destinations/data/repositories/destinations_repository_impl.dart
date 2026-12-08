import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/app_config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/destination_city.dart';
import '../../domain/repositories/destinations_repository.dart';
import '../models/destination_city_model.dart';

class DestinationsRepositoryImpl implements DestinationsRepository {
  DestinationsRepositoryImpl({
    http.Client? client,
    String? baseUrl,
    this._timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  @override
  Future<Either<Failure, List<DestinationCity>>> getDestinations() async {
    try {
      final uri = _buildEndpointUri('cities');
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        return Left(
          NetworkFailure(
            message:
                'Failed to load destinations (HTTP ${response.statusCode}).',
          ),
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const Left(
          FormatFailure(message: 'Expected JSON object for destinations.'),
        );
      }

      final rawCities = decoded['cities'];
      if (rawCities is! List) {
        return const Left(
          FormatFailure(message: 'Unexpected cities payload format.'),
        );
      }

      final destinations = <DestinationCity>[];
      for (final item in rawCities) {
        if (item is! Map<String, dynamic>) {
          return const Left(
            FormatFailure(message: 'Invalid destination item in payload.'),
          );
        }
        destinations.add(DestinationCityModel.fromJson(item).toEntity());
      }

      return Right(destinations);
    } on TimeoutException {
      return const Left(
        NetworkFailure(message: 'Timed out while loading destinations.'),
      );
    } on SocketException {
      return const Left(
        NetworkFailure(message: 'No network connection while loading cities.'),
      );
    } on http.ClientException {
      return const Left(
        NetworkFailure(message: 'Unable to reach the destinations service.'),
      );
    } on FormatException catch (e) {
      return Left(
        FormatFailure(message: 'Invalid JSON in cities: ${e.message}'),
      );
    } on TypeError {
      return const Left(
        FormatFailure(message: 'Unexpected field types in cities data.'),
      );
    }
  }

  Uri _buildEndpointUri(String path) {
    final normalizedBase = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(normalizedBase).resolve(normalizedPath);
  }
}
