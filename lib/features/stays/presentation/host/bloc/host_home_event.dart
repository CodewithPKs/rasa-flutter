part of 'host_home_bloc.dart';

sealed class HostHomeEvent {
  const HostHomeEvent();
}

/// Load (or reload, e.g. after coming back from the editor) everything.
class HostHomeOpened extends HostHomeEvent {
  const HostHomeOpened();
}

class HostListingPauseToggled extends HostHomeEvent {
  const HostListingPauseToggled(this.stayId, {required this.paused});
  final String stayId;
  final bool paused;
}

class HostListingPublishPressed extends HostHomeEvent {
  const HostListingPublishPressed(this.stayId);
  final String stayId;
}

class HostBookingAccepted extends HostHomeEvent {
  const HostBookingAccepted(this.bookingId);
  final String bookingId;
}

class HostBookingDeclined extends HostHomeEvent {
  const HostBookingDeclined(this.bookingId, [this.reason = '']);
  final String bookingId;
  final String reason;
}

class HostGuestCheckedIn extends HostHomeEvent {
  const HostGuestCheckedIn(this.bookingId, this.code);
  final String bookingId;
  final String code;
}

class HostBookingCancelled extends HostHomeEvent {
  const HostBookingCancelled(this.bookingId, this.reason);
  final String bookingId;
  final String reason;
}

class HostCallGuestPressed extends HostHomeEvent {
  const HostCallGuestPressed(this.phone);
  final String phone;
}

/// The host typed where to be paid.
class HostPayoutSaved extends HostHomeEvent {
  const HostPayoutSaved(this.payout);
  final HostPayout payout;
}
