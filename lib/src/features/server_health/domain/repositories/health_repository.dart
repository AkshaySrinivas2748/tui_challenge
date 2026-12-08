import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';

abstract interface class HealthRepository {
  Future<Either<Failure, bool>> checkHealth();
}
