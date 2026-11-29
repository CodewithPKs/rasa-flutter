part of 'nearby_bloc.dart';

sealed class NearbyEvent {
  const NearbyEvent();
}

class NearbyToggled extends NearbyEvent {
  const NearbyToggled({
    required this.eventId,
    required this.lng,
    required this.lat,
  });
  final String eventId;
  final double lng;
  final double lat;
}
