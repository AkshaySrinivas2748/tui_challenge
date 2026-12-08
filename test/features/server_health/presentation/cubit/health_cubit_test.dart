import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/usecases/check_server_health.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

class _MockCheckServerHealth extends Mock implements CheckServerHealth {}

void main() {
  late _MockCheckServerHealth mockCheckServerHealth;

  setUp(() {
    mockCheckServerHealth = _MockCheckServerHealth();
  });

  test('initial state has HealthStatus.initial', () {
    final cubit = HealthCubit(mockCheckServerHealth);
    expect(cubit.state.status, HealthStatus.initial);
    cubit.close();
  });

  blocTest<HealthCubit, HealthState>(
    'emits [checking, healthy] when CheckServerHealth returns Right(true)',
    build: () {
      when(() => mockCheckServerHealth())
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      return HealthCubit(mockCheckServerHealth);
    },
    act: (cubit) => cubit.checkHealth(),
    expect: () => [
      isA<HealthState>().having(
        (s) => s.status,
        'status',
        HealthStatus.checking,
      ),
      isA<HealthState>().having(
        (s) => s.status,
        'status',
        HealthStatus.healthy,
      ),
    ],
    verify: (_) {
      verify(() => mockCheckServerHealth()).called(1);
      verifyNoMoreInteractions(mockCheckServerHealth);
    },
  );

  blocTest<HealthCubit, HealthState>(
    'emits [checking, unhealthy] when CheckServerHealth returns Right(false)',
    build: () {
      when(() => mockCheckServerHealth())
          .thenAnswer((_) async => const Right<Failure, bool>(false));
      return HealthCubit(mockCheckServerHealth);
    },
    act: (cubit) => cubit.checkHealth(),
    expect: () => [
      isA<HealthState>().having(
        (s) => s.status,
        'status',
        HealthStatus.checking,
      ),
      isA<HealthState>().having(
        (s) => s.status,
        'status',
        HealthStatus.unhealthy,
      ),
    ],
    verify: (_) {
      verify(() => mockCheckServerHealth()).called(1);
      verifyNoMoreInteractions(mockCheckServerHealth);
    },
  );

  blocTest<HealthCubit, HealthState>(
    'emits [checking, unhealthy] when CheckServerHealth returns Left(Failure)',
    build: () {
      when(() => mockCheckServerHealth()).thenAnswer(
        (_) async => const Left<Failure, bool>(
          NetworkFailure(message: 'Health check timed out.'),
        ),
      );
      return HealthCubit(mockCheckServerHealth);
    },
    act: (cubit) => cubit.checkHealth(),
    expect: () => [
      isA<HealthState>().having(
        (s) => s.status,
        'status',
        HealthStatus.checking,
      ),
      isA<HealthState>()
          .having((s) => s.status, 'status', HealthStatus.unhealthy)
          .having(
            (s) => s.errorMessage,
            'errorMessage',
            'Health check timed out.',
          ),
    ],
    verify: (_) {
      verify(() => mockCheckServerHealth()).called(1);
      verifyNoMoreInteractions(mockCheckServerHealth);
    },
  );

  test(
    'does not emit after cubit is closed during an in-flight check',
    () async {
      when(() => mockCheckServerHealth()).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return const Right<Failure, bool>(true);
      });

      final cubit = HealthCubit(mockCheckServerHealth);
      final future = cubit.checkHealth();
      await cubit.close();
      await future;

      expect(cubit.state.status, HealthStatus.checking);
    },
  );
}
