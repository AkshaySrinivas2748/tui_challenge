import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/app_config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/repositories/connections_repository.dart';
import '../models/flight_connection_model.dart';
import '../../domain/entities/flight_connection.dart';

class ConnectionsRepositoryImpl implements ConnectionsRepository {
  ConnectionsRepositoryImpl({
    http.Client? client,
    String? baseUrl,
    this._timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  @override
  Future<Either<Failure, List<FlightConnection>>> getConnections() async {
    try {
      final uri = _buildEndpointUri('connections');
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode >= 500) {
        return Left(
          ServerFailure(
            message:
                'Server error loading connections (HTTP ${response.statusCode}).',
          ),
        );
      }

      if (response.statusCode != 200) {
        return Left(
          NetworkFailure(
            message:
                'Failed to load connections (HTTP ${response.statusCode}).',
          ),
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const Left(
          ParsingFailure(message: 'Expected a JSON object for connections.'),
        );
      }

      final rawConnections = decoded['connections'];
      if (rawConnections is! List) {
        return const Left(
          ParsingFailure(message: 'Missing or invalid connections list.'),
        );
      }

      final connections = <FlightConnection>[];
      for (final item in rawConnections) {
        if (item is! Map<String, dynamic>) {
          return const Left(
            ParsingFailure(message: 'Invalid connection item in payload.'),
          );
        }
        connections.add(FlightConnectionModel.fromJson(item).toEntity());
      }

      return Right(connections);
    } on TimeoutException {
      return const Left(
        TimeoutFailure(message: 'Timed out while loading flight connections.'),
      );
    } on SocketException {
      return const Left(
        NetworkFailure(message: 'No network connection while loading routes.'),
      );
    } on http.ClientException {
      return const Left(
        NetworkFailure(message: 'Unable to reach the connections service.'),
      );
    } on FormatException {
      return const Left(
        ParsingFailure(message: 'Invalid JSON received from connections API.'),
      );
    } on TypeError {
      return const Left(
        ParsingFailure(message: 'Unexpected field types in connections data.'),
      );
    }
  }

  Uri _buildEndpointUri(String path) {
    final normalizedBase = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(normalizedBase).resolve(normalizedPath);
  }
}
