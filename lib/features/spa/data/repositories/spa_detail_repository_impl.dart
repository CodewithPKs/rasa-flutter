import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/booking.dart';
import '../../domain/entities/spa_detail.dart';
import '../../domain/repositories/spa_detail_repository.dart';
import '../datasources/spa_detail_remote_data_source.dart';

class SpaDetailRepositoryImpl implements SpaDetailRepository {
  SpaDetailRepositoryImpl({required SpaDetailRemoteDataSource remote})
    : _remote = remote;
  final SpaDetailRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Something went wrong.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, SpaDetail>> getDetail(String spaId) =>
      _guard(() => _remote.getDetail(spaId));

  @override
  Future<Either<Failure, List<SlotInfo>>> availability({
    required String spaId,
    required String dateIso,
    required String serviceId,
  }) => _guard(() => _remote.availability(spaId, dateIso, serviceId));

  @override
  Future<Either<Failure, BookingQuote>> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  }) => _guard(
    () => _remote.quote(spaId: spaId, serviceId: serviceId, mode: mode),
  );

  @override
  Future<Either<Failure, Booking>> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  }) => _guard(
    () => _remote.createBooking(
      spaId: spaId,
      serviceId: serviceId,
      mode: mode,
      therapistPref: therapistPref,
      scheduledAtIso: scheduledAtIso,
      addressLine: addressLine,
      specialRequests: specialRequests,
    ),
  );
}
