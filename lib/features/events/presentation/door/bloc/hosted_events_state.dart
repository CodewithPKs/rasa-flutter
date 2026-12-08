part of 'hosted_events_bloc.dart';

enum HostedEventsStatus { loading, ready, failure }

class HostedEventsState extends Equatable {
  const HostedEventsState({
    this.status = HostedEventsStatus.loading,
    this.events = const [],
    this.failure,
    this.refreshes = 0,
  });

  final HostedEventsStatus status;
  final List<HostedEvent> events;
  final Failure? failure;

  /// Changes with every answer, so pull-to-refresh knows when to stop.
  final int refreshes;

  HostedEventsState copyWith({
    HostedEventsStatus? status,
    List<HostedEvent>? events,
    Failure? Function()? failure,
    int? refreshes,
  }) => HostedEventsState(
    status: status ?? this.status,
    events: events ?? this.events,
    failure: failure != null ? failure() : this.failure,
    refreshes: refreshes ?? this.refreshes,
  );

  @override
  List<Object?> get props => [status, events, failure, refreshes];
}
