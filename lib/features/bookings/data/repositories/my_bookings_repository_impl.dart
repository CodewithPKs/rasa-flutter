import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/my_bookings.dart';
import '../../domain/repositories/my_bookings_repository.dart';
import '../datasources/my_bookings_remote_data_source.dart';

class MyBookingsRepositoryImpl implements MyBookingsRepository {
  MyBookingsRepositoryImpl({required MyBookingsRemoteDataSource remote})
    : _remote = remote;
  final MyBookingsRemoteDataSource _remote;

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
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() => _guard(
    () async => (await _remote.spaBookings()).map((m) => m.toEntity()).toList(),
  );

  @override
  Future<Either<Failure, SpaBookingItem>> cancelSpaBooking(
    String id,
    String reason,
  ) => _guard(
    () async => (await _remote.cancelSpaBooking(id, reason)).toEntity(),
  );

  @override
  Future<Either<Failure, List<TicketItem>>> tickets() => _guard(
    () async => (await _remote.tickets()).map((m) => m.toEntity()).toList(),
  );
}
