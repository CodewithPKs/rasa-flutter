part of 'event_detail_bloc.dart';

enum EventDetailStatus { initial, loading, ready, failure }

enum TicketStage { idle, processing, done, failed }

class EventDetailState extends Equatable {
  const EventDetailState({
    this.status = EventDetailStatus.initial,
    this.event,
    this.quantity = 1,
    this.stage = TicketStage.idle,
    this.failure,
    this.tick = 0,
  });

  final EventDetailStatus status;
  final Event? event;
  final int quantity;
  final TicketStage stage;
  final Failure? failure;
  final int tick;

  EventDetailState copyWith({
    EventDetailStatus? status,
    Event? Function()? event,
    int? quantity,
    TicketStage? stage,
    Failure? Function()? failure,
    int? tick,
  }) {
    return EventDetailState(
      status: status ?? this.status,
      event: event != null ? event() : this.event,
      quantity: quantity ?? this.quantity,
      stage: stage ?? this.stage,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [status, event, quantity, stage, failure, tick];
}
