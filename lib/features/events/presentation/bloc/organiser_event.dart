part of 'organiser_bloc.dart';

sealed class OrganiserEvent {
  const OrganiserEvent();
}

class OrganiserStatusRequested extends OrganiserEvent {
  const OrganiserStatusRequested();
}

class OrganiserBecomePressed extends OrganiserEvent {
  const OrganiserBecomePressed({
    this.contact,
    required this.paymentDescription,
  });
  final String? contact;

  /// What the payment sheet says the payment is for, in the app language.
  final String paymentDescription;
}

class OrganiserEventSubmitted extends OrganiserEvent {
  const OrganiserEventSubmitted(this.params);
  final CreateEventParams params;
}
