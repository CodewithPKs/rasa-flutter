import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/event_entities.dart';

abstract interface class EventsRepository {
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  });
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
  Future<Either<Failure, bool>> organiserStatus();
  Future<Either<Failure, Event>> createEvent({
    required String title,
    required String venue,
    required String city,
    required double lng,
    required double lat,
    required String startAtIso,
    required int priceMinor,
    required int capacity,
  });
}
