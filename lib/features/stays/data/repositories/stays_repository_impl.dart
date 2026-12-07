import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/features/location/data/datasources/device_location_source.dart';
import 'package:rasa/features/profile/data/datasources/profile_media_remote_data_source.dart';

import '../../domain/entities/stay_entities.dart';
import '../../domain/repositories/stays_repository.dart';
import '../datasources/stays_remote_data_source.dart';
import '../models/stay_models.dart';

class StaysRepositoryImpl implements StaysRepository {
  StaysRepositoryImpl({
    required StaysRemoteDataSource remote,
    required ProfileMediaRemoteDataSource media,
    required DeviceLocationSource location,
  }) : _remote = remote,
       _media = media,
       _location = location;

  final StaysRemoteDataSource _remote;
  final ProfileMediaRemoteDataSource _media;
  final DeviceLocationSource _location;

  /// The server's messages are written for people; show them as they are.
  /// An answer without one keeps the message empty, and the screen words it
  /// in the app's language (`staysFailureMessage`).
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? '',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<StayCard>>> browse(StaySearch s) => _guard(
    () async => (await _remote.browse({
      'limit': 40,
      if (s.lat != null && s.lng != null) 'lat': s.lat,
      if (s.lat != null && s.lng != null) 'lng': s.lng,
      if (s.city != null && s.city!.isNotEmpty) 'city': s.city,
      if (s.checkIn != null) 'checkIn': s.checkIn,
      if (s.checkOut != null) 'checkOut': s.checkOut,
      'guests': s.guests,
      if (s.coupleFriendly) 'coupleFriendly': 'true',
      if (s.kind != null) 'kind': s.kind!.apiValue,
    })).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, StayDetail>> detail(String stayId) =>
      _guard(() async => (await _remote.detail(stayId)).toEntity());

  @override
  Future<Either<Failure, StayQuote>> quote(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
  }) => _guard(
    () async => (await _remote.quote(stayId, {
      'checkIn': checkIn,
      'checkOut': checkOut,
      'guests': guests,
    })).toEntity(),
  );

  @override
  Future<Either<Failure, Trip>> book(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
    String note = '',
  }) => _guard(
    () async => (await _remote.book(stayId, {
      'checkIn': checkIn,
      'checkOut': checkOut,
      'guests': guests,
      if (note.trim().isNotEmpty) 'note': note.trim(),
    })).toEntity(),
  );

  @override
  Future<Either<Failure, List<Trip>>> trips() => _guard(
    () async => (await _remote.trips()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, Trip>> trip(String bookingId) =>
      _guard(() async => (await _remote.trip(bookingId)).toEntity());

  @override
  Future<Either<Failure, Trip>> cancelTrip(String bookingId, String reason) =>
      _guard(
        () async => (await _remote.cancelTrip(bookingId, reason)).toEntity(),
      );

  @override
  Future<Either<Failure, HostStatus>> hostStatus() =>
      _guard(() async => (await _remote.hostStatus()).toEntity());

  @override
  Future<Either<Failure, List<HostListing>>> myListings() => _guard(
    () async => (await _remote.myListings()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, HostListing>> saveListing(
    String? stayId,
    StayDraft draft,
  ) => _guard(
    () async => (await _remote.saveListing(
      stayId,
      StayDraftModel.fromEntity(draft),
    )).toEntity(),
  );

  @override
  Future<Either<Failure, HostListing>> publish(String stayId) =>
      _guard(() async => (await _remote.publish(stayId)).toEntity());

  @override
  Future<Either<Failure, HostListing>> setPaused(String stayId, bool paused) =>
      _guard(() async => (await _remote.setPaused(stayId, paused)).toEntity());

  @override
  Future<Either<Failure, HostListing>> setBlockedDates(
    String stayId,
    List<NightRange> ranges,
  ) => _guard(
    () async => (await _remote.setBlockedDates(
      stayId,
      ranges.map(NightRangeModel.fromEntity).toList(),
    )).toEntity(),
  );

  @override
  Future<Either<Failure, List<HostBooking>>> hostBookings() => _guard(
    () async =>
        (await _remote.hostBookings()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, HostBooking>> accept(String bookingId) => _guard(
    () async => (await _remote.hostAction(
      Endpoints.hostBookingAccept,
      bookingId,
    )).toEntity(),
  );

  @override
  Future<Either<Failure, HostBooking>> decline(
    String bookingId,
    String reason,
  ) => _guard(
    () async => (await _remote.hostAction(
      Endpoints.hostBookingDecline,
      bookingId,
      {'reason': reason},
    )).toEntity(),
  );

  @override
  Future<Either<Failure, HostBooking>> cancelAsHost(
    String bookingId,
    String reason,
  ) => _guard(
    () async => (await _remote.hostAction(
      Endpoints.hostBookingCancel,
      bookingId,
      {'reason': reason},
    )).toEntity(),
  );

  @override
  Future<Either<Failure, HostBooking>> checkIn(String bookingId, String code) =>
      _guard(
        () async => (await _remote.hostAction(
          Endpoints.hostBookingCheckIn,
          bookingId,
          {'code': code},
        )).toEntity(),
      );

  @override
  Future<Either<Failure, HostEarnings>> earnings() =>
      _guard(() async => (await _remote.earnings()).toEntity());

  @override
  Future<Either<Failure, HostStatus>> setPayout(HostPayout payout) => _guard(
    () async => (await _remote.setPayout({
      'upiId': payout.upiId.trim(),
      'accountName': payout.accountName.trim(),
    })).toEntity(),
  );

  @override
  Future<Either<Failure, String>> uploadPhoto(
    List<int> bytes,
    String contentType,
  ) => _guard(() async {
    final ticket = await _media.createUploadUrl(
      purpose: 'stay_photo',
      contentType: contentType,
    );
    await _media.putBytes(ticket.uploadUrl, bytes, contentType);
    return ticket.publicUrl;
  });

  @override
  Future<Either<Failure, ({double lat, double lng})?>> currentPosition() async {
    try {
      return Right(
        await _location.current().timeout(const Duration(seconds: 15)),
      );
    } catch (_) {
      return const Right(null);
    }
  }
}
