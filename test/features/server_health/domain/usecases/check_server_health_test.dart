import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/repositories/health_repository.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/usecases/check_server_health.dart';

class _MockHealthRepository extends Mock implements HealthRepository {}

void main() {
  late _MockHealthRepository mockRepository;
  late CheckServerHealth useCase;

  setUp(() {
    mockRepository = _MockHealthRepository();
    useCase = CheckServerHealth(mockRepository);
  });

  test(
    'returns Right(true) when repository reports server is healthy',
    () async {
      when(() => mockRepository.checkHealth())
          .thenAnswer((_) async => const Right<Failure, bool>(true));

      final result = await useCase();

      expect(result, const Right<Failure, bool>(true));
      verify(() => mockRepository.checkHealth()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test(
    'returns Right(false) when repository reports server is unhealthy',
    () async {
      when(() => mockRepository.checkHealth())
          .thenAnswer((_) async => const Right<Failure, bool>(false));

      final result = await useCase();

      expect(result, const Right<Failure, bool>(false));
      verify(() => mockRepository.checkHealth()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test(
    'returns Left(Failure) when repository fails with a NetworkFailure',
    () async {
      const failure = NetworkFailure(message: 'Health check timed out.');
      when(() => mockRepository.checkHealth())
          .thenAnswer((_) async => const Left<Failure, bool>(failure));

      final result = await useCase();

      expect(result, const Left<Failure, bool>(failure));
      verify(() => mockRepository.checkHealth()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );
}
