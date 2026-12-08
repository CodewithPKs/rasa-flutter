import 'package:equatable/equatable.dart';

/// Something unfinished that stops an account from being deleted. [code] is
/// the API's word for it.
enum DeletionBlocker {
  businessAccount('business_account'),
  spaBookings('spa_bookings'),
  trips('trips'),
  hostedStays('hosted_stays'),
  hostPayouts('host_payouts'),
  hostedEvents('hosted_events');

  const DeletionBlocker(this.code);
  final String code;
}

/// What the server says before an account is deleted.
class DeletionCheck extends Equatable {
  const DeletionCheck({
    this.canDelete = false,
    this.blockers = const [],
    this.hasPlus = false,
    this.upcomingTickets = 0,
  });

  final bool canDelete;
  final List<DeletionBlocker> blockers;

  /// Lost for good, and not refunded.
  final bool hasPlus;
  final int upcomingTickets;

  @override
  List<Object?> get props => [canDelete, blockers, hasPlus, upcomingTickets];
}
