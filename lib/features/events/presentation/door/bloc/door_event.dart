part of 'door_bloc.dart';

sealed class DoorEvent {
  const DoorEvent();
}

class DoorOpened extends DoorEvent {
  const DoorOpened(this.event);
  final HostedEvent event;
}

class DoorCodeSubmitted extends DoorEvent {
  const DoorCodeSubmitted(this.code);
  final String code;
}
