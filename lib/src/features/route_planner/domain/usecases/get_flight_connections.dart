import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/flight_connection.dart';
import '../repositories/connections_repository.dart';

class GetFlightConnections {
  const GetFlightConnections(this._repository);

  final ConnectionsRepository _repository;

  Future<Either<Failure, List<FlightConnection>>> call() =>
      _repository.getConnections();
}
