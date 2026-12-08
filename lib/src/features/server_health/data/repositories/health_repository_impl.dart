import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/app_config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/repositories/health_repository.dart';

class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl({
    http.Client? client,
    String? baseUrl,
    this._timeout = const Duration(seconds: 5),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  @override
  Future<Either<Failure, bool>> checkHealth() async {
    try {
      final uri = _buildEndpointUri('health');
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        return const Right(true);
      }

      if (response.statusCode >= 500) {
        return Left(
          NetworkFailure(
            message:
                'Health check failed with server error (HTTP ${response.statusCode}).',
          ),
        );
      }

      return Right(false);
    } on TimeoutException {
      return const Left(NetworkFailure(message: 'Health check timed out.'));
    } on SocketException {
      return const Left(
        NetworkFailure(message: 'No network connection during health check.'),
      );
    } on http.ClientException {
      return const Left(
        NetworkFailure(message: 'Unable to reach the health service.'),
      );
    }
  }

  Uri _buildEndpointUri(String path) {
    final normalizedBase = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(normalizedBase).resolve(normalizedPath);
  }
}
