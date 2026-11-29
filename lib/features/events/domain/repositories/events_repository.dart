import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/event_entities.dart';

abstract interface class EventsRepository {
  Future<Either<Failure, List<Event>>> browse({String? city});
  Future<Either<Failure, Event>> getById(String id);
  Future<Either<Failure, Ticket>> buyTicket({
    required String eventId,
    required int quantity,
  });
  Future<Either<Failure, List<NearbyPerson>>> nearby(String eventId);
  Future<Either<Failure, Unit>> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  });
  Future<Either<Failure, Unit>> disableNearby(String eventId);
}
