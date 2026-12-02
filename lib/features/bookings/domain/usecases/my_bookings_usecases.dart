import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/my_bookings.dart';
import '../repositories/my_bookings_repository.dart';

class GetSpaBookings implements UseCase<List<SpaBookingItem>, NoParams> {
  const GetSpaBookings(this._r);
  final MyBookingsRepository _r;
  @override
  Future<Either<Failure, List<SpaBookingItem>>> call(NoParams _) =>
      _r.spaBookings();
}

class CancelSpaParams {
  const CancelSpaParams(this.id, [this.reason = '']);
  final String id;
  final String reason;
}

class CancelSpaBooking implements UseCase<SpaBookingItem, CancelSpaParams> {
  const CancelSpaBooking(this._r);
  final MyBookingsRepository _r;
  @override
  Future<Either<Failure, SpaBookingItem>> call(CancelSpaParams p) =>
      _r.cancelSpaBooking(p.id, p.reason);
}

class GetMyTickets implements UseCase<List<TicketItem>, NoParams> {
  const GetMyTickets(this._r);
  final MyBookingsRepository _r;
  @override
  Future<Either<Failure, List<TicketItem>>> call(NoParams _) => _r.tickets();
}
