import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/stay_entities.dart';
import '../repositories/stays_repository.dart';

// ------------------------------------------------------------------ guest

class BrowseStays implements UseCase<List<StayCard>, StaySearch> {
  const BrowseStays(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, List<StayCard>>> call(StaySearch p) => _r.browse(p);
}

class GetStayDetail implements UseCase<StayDetail, String> {
  const GetStayDetail(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, StayDetail>> call(String id) => _r.detail(id);
}

class StayDatesParams {
  const StayDatesParams({
    required this.stayId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    this.note = '',
  });
  final String stayId;
  final String checkIn;
  final String checkOut;
  final int guests;
  final String note;
}

class QuoteStay implements UseCase<StayQuote, StayDatesParams> {
  const QuoteStay(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, StayQuote>> call(StayDatesParams p) => _r.quote(
    p.stayId,
    checkIn: p.checkIn,
    checkOut: p.checkOut,
    guests: p.guests,
  );
}

class BookStay implements UseCase<Trip, StayDatesParams> {
  const BookStay(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, Trip>> call(StayDatesParams p) => _r.book(
    p.stayId,
    checkIn: p.checkIn,
    checkOut: p.checkOut,
    guests: p.guests,
    note: p.note,
  );
}

class GetTrips implements UseCase<List<Trip>, NoParams> {
  const GetTrips(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, List<Trip>>> call(NoParams _) => _r.trips();
}

class GetTrip implements UseCase<Trip, String> {
  const GetTrip(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, Trip>> call(String id) => _r.trip(id);
}

class ReasonParams {
  const ReasonParams(this.id, [this.reason = '']);
  final String id;
  final String reason;
}

class CancelTrip implements UseCase<Trip, ReasonParams> {
  const CancelTrip(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, Trip>> call(ReasonParams p) =>
      _r.cancelTrip(p.id, p.reason);
}

// ------------------------------------------------------------------- host

class GetHostStatus implements UseCase<HostStatus, NoParams> {
  const GetHostStatus(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostStatus>> call(NoParams _) => _r.hostStatus();
}

class GetMyListings implements UseCase<List<HostListing>, NoParams> {
  const GetMyListings(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, List<HostListing>>> call(NoParams _) =>
      _r.myListings();
}

class SaveListingParams {
  const SaveListingParams({this.stayId, required this.draft});
  final String? stayId;
  final StayDraft draft;
}

class SaveListing implements UseCase<HostListing, SaveListingParams> {
  const SaveListing(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostListing>> call(SaveListingParams p) =>
      _r.saveListing(p.stayId, p.draft);
}

class PublishListing implements UseCase<HostListing, String> {
  const PublishListing(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostListing>> call(String id) => _r.publish(id);
}

class PauseParams {
  const PauseParams(this.stayId, {required this.paused});
  final String stayId;
  final bool paused;
}

class SetListingPaused implements UseCase<HostListing, PauseParams> {
  const SetListingPaused(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostListing>> call(PauseParams p) =>
      _r.setPaused(p.stayId, p.paused);
}

class BlockedDatesParams {
  const BlockedDatesParams(this.stayId, this.ranges);
  final String stayId;
  final List<NightRange> ranges;
}

class SetBlockedDates implements UseCase<HostListing, BlockedDatesParams> {
  const SetBlockedDates(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostListing>> call(BlockedDatesParams p) =>
      _r.setBlockedDates(p.stayId, p.ranges);
}

class GetHostBookings implements UseCase<List<HostBooking>, NoParams> {
  const GetHostBookings(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, List<HostBooking>>> call(NoParams _) =>
      _r.hostBookings();
}

class AcceptBooking implements UseCase<HostBooking, String> {
  const AcceptBooking(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostBooking>> call(String id) => _r.accept(id);
}

class DeclineBooking implements UseCase<HostBooking, ReasonParams> {
  const DeclineBooking(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostBooking>> call(ReasonParams p) =>
      _r.decline(p.id, p.reason);
}

class CancelAsHost implements UseCase<HostBooking, ReasonParams> {
  const CancelAsHost(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostBooking>> call(ReasonParams p) =>
      _r.cancelAsHost(p.id, p.reason);
}

class CheckInParams {
  const CheckInParams(this.bookingId, this.code);
  final String bookingId;
  final String code;
}

class CheckInGuest implements UseCase<HostBooking, CheckInParams> {
  const CheckInGuest(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostBooking>> call(CheckInParams p) =>
      _r.checkIn(p.bookingId, p.code);
}

class GetHostEarnings implements UseCase<HostEarnings, NoParams> {
  const GetHostEarnings(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostEarnings>> call(NoParams _) => _r.earnings();
}

class SetHostPayout implements UseCase<HostStatus, HostPayout> {
  const SetHostPayout(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, HostStatus>> call(HostPayout p) => _r.setPayout(p);
}

class PhotoParams {
  const PhotoParams(this.bytes, this.contentType);
  final List<int> bytes;
  final String contentType;
}

class UploadStayPhoto implements UseCase<String, PhotoParams> {
  const UploadStayPhoto(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, String>> call(PhotoParams p) =>
      _r.uploadPhoto(p.bytes, p.contentType);
}

class GetCurrentPosition
    implements UseCase<({double lat, double lng})?, NoParams> {
  const GetCurrentPosition(this._r);
  final StaysRepository _r;
  @override
  Future<Either<Failure, ({double lat, double lng})?>> call(NoParams _) =>
      _r.currentPosition();
}
