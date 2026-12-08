import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/door_entities.dart';

abstract interface class DoorRepository {
  Future<Either<Failure, List<HostedEvent>>> hostedEvents();

  /// Lets in the ticket with this typed [code]; each works once.
  Future<Either<Failure, Admission>> checkIn({
    required String eventId,
    required String code,
  });
}
