import 'package:tui_mobility_hub/src/features/server_health/domain/repositories/health_repository.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';

class MockHealthRepository implements HealthRepository {
  @override
  Future<Either<Failure, bool>> checkHealth() async {
    return Right(true);
  }
}
