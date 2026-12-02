part of 'trips_bloc.dart';

sealed class TripsEvent {
  const TripsEvent();
}

class TripsOpened extends TripsEvent {
  const TripsOpened();
}

/// Open one trip; [initial] shows at once while the fresh copy loads.
class TripOpened extends TripsEvent {
  const TripOpened(this.tripId, {this.initial});
  final String tripId;
  final Trip? initial;
}

class TripCancelPressed extends TripsEvent {
  const TripCancelPressed([this.reason = '']);
  final String reason;
}

class TripCallHostPressed extends TripsEvent {
  const TripCallHostPressed();
}

class TripDirectionsPressed extends TripsEvent {
  const TripDirectionsPressed();
}
