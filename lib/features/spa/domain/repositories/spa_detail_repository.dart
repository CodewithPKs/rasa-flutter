import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/booking.dart';
import '../entities/spa_detail.dart';

abstract interface class SpaDetailRepository {
  Future<Either<Failure, SpaDetail>> getDetail(String spaId);

  Future<Either<Failure, List<SlotInfo>>> availability({
    required String spaId,
    required String dateIso,
    required String serviceId,
  });

  Future<Either<Failure, BookingQuote>> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  });

  Future<Either<Failure, Booking>> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  });
}
