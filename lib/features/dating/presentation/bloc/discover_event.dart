part of 'discover_bloc.dart';

sealed class DiscoverEvent {
  const DiscoverEvent();
}

/// (Re)check the profile gate and load the deck — people in [city] first.
class DiscoverRequested extends DiscoverEvent {
  const DiscoverRequested({this.city});
  final String? city;
}

class DiscoverSwiped extends DiscoverEvent {
  const DiscoverSwiped(this.type); // like | super_like | pass
  final String type;
}
