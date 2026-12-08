import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../repositories/health_repository.dart';

class CheckServerHealth {
  const CheckServerHealth(this._repository);

  final HealthRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.checkHealth();
}
