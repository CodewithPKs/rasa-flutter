part of 'stays_browse_bloc.dart';

sealed class StaysBrowseEvent {
  const StaysBrowseEvent();
}

class StaysBrowseOpened extends StaysBrowseEvent {
  const StaysBrowseOpened({this.lat, this.lng, this.city});
  final double? lat;
  final double? lng;
  final String? city;
}

/// null dates = "any dates".
class StaysDatesChanged extends StaysBrowseEvent {
  const StaysDatesChanged(this.checkIn, this.checkOut);
  final String? checkIn;
  final String? checkOut;
}

class StaysGuestsChanged extends StaysBrowseEvent {
  const StaysGuestsChanged(this.guests);
  final int guests;
}

class StaysFilterChanged extends StaysBrowseEvent {
  const StaysFilterChanged({required this.coupleFriendly, this.kind});
  final bool coupleFriendly;
  final StayKind? kind;
}

class StaysRefreshed extends StaysBrowseEvent {
  const StaysRefreshed();
}
