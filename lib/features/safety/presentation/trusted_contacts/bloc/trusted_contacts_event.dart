part of 'trusted_contacts_bloc.dart';

sealed class TrustedContactsEvent {
  const TrustedContactsEvent();
}

class TrustedContactsOpened extends TrustedContactsEvent {
  const TrustedContactsOpened();
}

class TrustedContactAdded extends TrustedContactsEvent {
  const TrustedContactAdded();
}

class TrustedContactRemoved extends TrustedContactsEvent {
  const TrustedContactRemoved(this.id);
  final int id;
}

class TrustedContactEdited extends TrustedContactsEvent {
  const TrustedContactEdited(this.id, {this.name, this.phone});
  final int id;
  final String? name;
  final String? phone;
}

class TrustedContactsSaved extends TrustedContactsEvent {
  const TrustedContactsSaved();
}
