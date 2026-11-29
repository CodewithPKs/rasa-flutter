import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/booking.dart';
import '../entities/spa_detail.dart';
import '../repositories/spa_detail_repository.dart';

class GetSpaDetail implements UseCase<SpaDetail, String> {
  const GetSpaDetail(this._repo);
  final SpaDetailRepository _repo;
  @override
  Future<Either<Failure, SpaDetail>> call(String spaId) =>
      _repo.getDetail(spaId);
}

class GetAvailability implements UseCase<List<SlotInfo>, AvailabilityParams> {
  const GetAvailability(this._repo);
  final SpaDetailRepository _repo;
  @override
  Future<Either<Failure, List<SlotInfo>>> call(AvailabilityParams p) => _repo
      .availability(spaId: p.spaId, dateIso: p.dateIso, serviceId: p.serviceId);
}

class AvailabilityParams extends Equatable {
  const AvailabilityParams({
    required this.spaId,
    required this.dateIso,
    required this.serviceId,
  });
  final String spaId;
  final String dateIso;
  final String serviceId;
  @override
  List<Object?> get props => [spaId, dateIso, serviceId];
}

class QuoteBooking implements UseCase<BookingQuote, QuoteParams> {
  const QuoteBooking(this._repo);
  final SpaDetailRepository _repo;
  @override
  Future<Either<Failure, BookingQuote>> call(QuoteParams p) =>
      _repo.quote(spaId: p.spaId, serviceId: p.serviceId, mode: p.mode);
}

class QuoteParams extends Equatable {
  const QuoteParams({
    required this.spaId,
    required this.serviceId,
    required this.mode,
  });
  final String spaId;
  final String serviceId;
  final String mode;
  @override
  List<Object?> get props => [spaId, serviceId, mode];
}

class CreateBooking implements UseCase<Booking, CreateBookingParams> {
  const CreateBooking(this._repo);
  final SpaDetailRepository _repo;
  @override
  Future<Either<Failure, Booking>> call(CreateBookingParams p) =>
      _repo.createBooking(
        spaId: p.spaId,
        serviceId: p.serviceId,
        mode: p.mode,
        therapistPref: p.therapistPref,
        scheduledAtIso: p.scheduledAtIso,
        addressLine: p.addressLine,
        specialRequests: p.specialRequests,
      );
}

class CreateBookingParams extends Equatable {
  const CreateBookingParams({
    required this.spaId,
    required this.serviceId,
    required this.mode,
    required this.therapistPref,
    required this.scheduledAtIso,
    this.addressLine,
    this.specialRequests,
  });
  final String spaId;
  final String serviceId;
  final String mode;
  final String therapistPref;
  final String scheduledAtIso;
  final String? addressLine;
  final String? specialRequests;
  @override
  List<Object?> get props => [
    spaId,
    serviceId,
    mode,
    therapistPref,
    scheduledAtIso,
  ];
}
