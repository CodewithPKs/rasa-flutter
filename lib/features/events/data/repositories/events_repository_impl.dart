import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/event_entities.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_remote_data_source.dart';

class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl({required EventsRemoteDataSource remote})
    : _remote = remote;
  final EventsRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Something went wrong.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) => _guard(() => _remote.browse(city: city, lng: lng, lat: lat));

  @override
  Future<Either<Failure, Event>> getById(String id) =>
      _guard(() => _remote.getById(id));

  @override
  Future<Either<Failure, Ticket>> buyTicket({
    required String eventId,
    required int quantity,
  }) => _guard(() => _remote.buyTicket(eventId: eventId, quantity: quantity));

  @override
  Future<Either<Failure, List<NearbyPerson>>> nearby(String eventId) =>
      _guard(() => _remote.nearby(eventId));

  @override
  Future<Either<Failure, Unit>> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  }) => _guard(() async {
    await _remote.enableNearby(eventId: eventId, lng: lng, lat: lat);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> disableNearby(String eventId) =>
      _guard(() async {
        await _remote.disableNearby(eventId);
        return unit;
      });

  @override
  Future<Either<Failure, bool>> organiserStatus() =>
      _guard(() => _remote.organiserStatus());

  @override
  Future<Either<Failure, Event>> createEvent({
    required String title,
    required String venue,
    required String city,
    required double lng,
    required double lat,
    required String startAtIso,
    required int priceMinor,
    required int capacity,
  }) => _guard(
    () => _remote.createEvent(
      title: title,
      venue: venue,
      city: city,
      lng: lng,
      lat: lat,
      startAtIso: startAtIso,
      priceMinor: priceMinor,
      capacity: capacity,
    ),
  );
}
