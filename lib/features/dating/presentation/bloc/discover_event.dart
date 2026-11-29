part of 'discover_bloc.dart';

sealed class DiscoverEvent {
  const DiscoverEvent();
}

class DiscoverRequested extends DiscoverEvent {
  const DiscoverRequested();
}

class DiscoverSwiped extends DiscoverEvent {
  const DiscoverSwiped(this.type); // like | super_like | pass
  final String type;
}
