part of 'hosted_events_bloc.dart';

sealed class HostedEventsEvent {
  const HostedEventsEvent();
}

class HostedEventsRequested extends HostedEventsEvent {
  const HostedEventsRequested();
}
