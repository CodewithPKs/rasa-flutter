import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/event_entities.dart';
import '../repositories/events_repository.dart';

class BrowseEvents implements UseCase<List<Event>, BrowseEventsParams> {
  const BrowseEvents(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, List<Event>>> call(BrowseEventsParams p) =>
      _r.browse(city: p.city, lng: p.lng, lat: p.lat);
}

class BrowseEventsParams extends Equatable {
  const BrowseEventsParams({this.city, this.lng, this.lat});
  final String? city;
  final double? lng;
  final double? lat;
  @override
  List<Object?> get props => [city, lng, lat];
}

class GetEvent implements UseCase<Event, String> {
  const GetEvent(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, Event>> call(String id) => _r.getById(id);
}

class BuyTicket implements UseCase<Ticket, BuyTicketParams> {
  const BuyTicket(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, Ticket>> call(BuyTicketParams p) =>
      _r.buyTicket(eventId: p.eventId, quantity: p.quantity);
}

class BuyTicketParams extends Equatable {
  const BuyTicketParams({required this.eventId, required this.quantity});
  final String eventId;
  final int quantity;
  @override
  List<Object?> get props => [eventId, quantity];
}

class GetNearby implements UseCase<List<NearbyPerson>, String> {
  const GetNearby(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, List<NearbyPerson>>> call(String eventId) =>
      _r.nearby(eventId);
}

class EnableNearby implements UseCase<Unit, EnableNearbyParams> {
  const EnableNearby(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, Unit>> call(EnableNearbyParams p) =>
      _r.enableNearby(eventId: p.eventId, lng: p.lng, lat: p.lat);
}

class EnableNearbyParams extends Equatable {
  const EnableNearbyParams({
    required this.eventId,
    required this.lng,
    required this.lat,
  });
  final String eventId;
  final double lng;
  final double lat;
  @override
  List<Object?> get props => [eventId, lng, lat];
}

class DisableNearby implements UseCase<Unit, String> {
  const DisableNearby(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String eventId) =>
      _r.disableNearby(eventId);
}

class GetOrganiserStatus implements UseCase<bool, NoParams> {
  const GetOrganiserStatus(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, bool>> call(NoParams _) => _r.organiserStatus();
}

class CreateUserEvent implements UseCase<Event, CreateEventParams> {
  const CreateUserEvent(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, Event>> call(CreateEventParams p) => _r.createEvent(
    title: p.title,
    venue: p.venue,
    city: p.city,
    lng: p.lng,
    lat: p.lat,
    startAtIso: p.startAtIso,
    priceMinor: p.priceMinor,
    capacity: p.capacity,
  );
}

class CreateEventParams extends Equatable {
  const CreateEventParams({
    required this.title,
    required this.venue,
    required this.city,
    required this.lng,
    required this.lat,
    required this.startAtIso,
    required this.priceMinor,
    required this.capacity,
  });
  final String title;
  final String venue;
  final String city;
  final double lng;
  final double lat;
  final String startAtIso;
  final int priceMinor;
  final int capacity;
  @override
  List<Object?> get props => [
    title,
    venue,
    city,
    startAtIso,
    priceMinor,
    capacity,
  ];
}
