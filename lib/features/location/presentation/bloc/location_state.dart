part of 'location_bloc.dart';

/// unknown = still restoring · none = never set (show onboarding) · ready.
enum LocationStatus { unknown, none, ready }

class LocationState extends Equatable {
  const LocationState({
    this.status = LocationStatus.unknown,
    this.location,
    this.detecting = false,
    this.failure,
    this.tick = 0,
  });

  final LocationStatus status;
  final UserLocation? location;
  final bool detecting;

  /// One-shot message for a listener; [tick] changes every time.
  final Failure? failure;
  final int tick;

  String get city => location?.city ?? kLiveCities.first.name;

  LocationState copyWith({
    LocationStatus? status,
    UserLocation? Function()? location,
    bool? detecting,
    Failure? Function()? failure,
    int? tick,
  }) {
    return LocationState(
      status: status ?? this.status,
      location: location != null ? location() : this.location,
      detecting: detecting ?? this.detecting,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [status, location, detecting, failure, tick];
}
