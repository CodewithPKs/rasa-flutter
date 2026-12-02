import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/stay_entities.dart';

abstract interface class StaysRepository {
  // ----- guest
  Future<Either<Failure, List<StayCard>>> browse(StaySearch search);
  Future<Either<Failure, StayDetail>> detail(String stayId);
  Future<Either<Failure, StayQuote>> quote(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
  });
  Future<Either<Failure, Trip>> book(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
    String note,
  });
  Future<Either<Failure, List<Trip>>> trips();
  Future<Either<Failure, Trip>> trip(String bookingId);
  Future<Either<Failure, Trip>> cancelTrip(String bookingId, String reason);

  // ----- host
  Future<Either<Failure, HostStatus>> hostStatus();
  Future<Either<Failure, List<HostListing>>> myListings();
  Future<Either<Failure, HostListing>> saveListing(
    String? stayId,
    StayDraft draft,
  );
  Future<Either<Failure, HostListing>> publish(String stayId);
  Future<Either<Failure, HostListing>> setPaused(String stayId, bool paused);
  Future<Either<Failure, HostListing>> setBlockedDates(
    String stayId,
    List<NightRange> ranges,
  );
  Future<Either<Failure, List<HostBooking>>> hostBookings();
  Future<Either<Failure, HostBooking>> accept(String bookingId);
  Future<Either<Failure, HostBooking>> decline(String bookingId, String reason);
  Future<Either<Failure, HostBooking>> cancelAsHost(
    String bookingId,
    String reason,
  );
  Future<Either<Failure, HostBooking>> checkIn(String bookingId, String code);
  Future<Either<Failure, HostEarnings>> earnings();
  Future<Either<Failure, HostStatus>> setPayout(HostPayout payout);

  /// Uploads a listing photo; returns its public URL.
  Future<Either<Failure, String>> uploadPhoto(
    List<int> bytes,
    String contentType,
  );

  /// Where the phone is (to pin the home). Right(null) if unavailable.
  Future<Either<Failure, ({double lat, double lng})?>> currentPosition();
}
