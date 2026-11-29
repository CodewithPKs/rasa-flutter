part of 'organiser_bloc.dart';

sealed class OrganiserEvent {
  const OrganiserEvent();
}

class OrganiserStatusRequested extends OrganiserEvent {
  const OrganiserStatusRequested();
}

class OrganiserBecomePressed extends OrganiserEvent {
  const OrganiserBecomePressed({this.contact});
  final String? contact;
}

class OrganiserEventSubmitted extends OrganiserEvent {
  const OrganiserEventSubmitted(this.params);
  final CreateEventParams params;
}
