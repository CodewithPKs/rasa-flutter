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

/// Rasa Plus: undo the last pass.
class DiscoverRewindPressed extends DiscoverEvent {
  const DiscoverRewindPressed();
}

/// They were blocked or reported — take them out of the deck.
class DiscoverProfileRemoved extends DiscoverEvent {
  const DiscoverProfileRemoved(this.userId);
  final String userId;
}
