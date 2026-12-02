part of 'my_bookings_bloc.dart';

sealed class MyBookingsEvent {
  const MyBookingsEvent();
}

class MyBookingsOpened extends MyBookingsEvent {
  const MyBookingsOpened();
}

class SpaBookingCancelPressed extends MyBookingsEvent {
  const SpaBookingCancelPressed(this.id);
  final String id;
}
