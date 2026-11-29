import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/event_entities.dart';
import '../repositories/events_repository.dart';

class BrowseEvents implements UseCase<List<Event>, String?> {
  const BrowseEvents(this._r);
  final EventsRepository _r;
  @override
  Future<Either<Failure, List<Event>>> call(String? city) =>
      _r.browse(city: city);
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
