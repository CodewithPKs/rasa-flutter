import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/my_bookings.dart';

abstract interface class MyBookingsRepository {
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings();
  Future<Either<Failure, SpaBookingItem>> cancelSpaBooking(
    String id,
    String reason,
  );
  Future<Either<Failure, List<TicketItem>>> tickets();
}
