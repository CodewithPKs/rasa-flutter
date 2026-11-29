part of 'event_detail_bloc.dart';

sealed class EventDetailEvent {
  const EventDetailEvent();
}

class EventDetailRequested extends EventDetailEvent {
  const EventDetailRequested(this.eventId);
  final String eventId;
}

class EventQtyChanged extends EventDetailEvent {
  const EventQtyChanged(this.delta);
  final int delta;
}

class EventBookPressed extends EventDetailEvent {
  const EventBookPressed({this.contact});
  final String? contact;
}
