import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/door_entities.dart';
import '../repositories/door_repository.dart';

class GetHostedEvents implements UseCase<List<HostedEvent>, NoParams> {
  const GetHostedEvents(this._repository);
  final DoorRepository _repository;
  @override
  Future<Either<Failure, List<HostedEvent>>> call(NoParams params) =>
      _repository.hostedEvents();
}

class CheckInTicket implements UseCase<Admission, CheckInParams> {
  const CheckInTicket(this._repository);
  final DoorRepository _repository;
  @override
  Future<Either<Failure, Admission>> call(CheckInParams params) =>
      _repository.checkIn(eventId: params.eventId, code: params.code);
}

class CheckInParams extends Equatable {
  const CheckInParams({required this.eventId, required this.code});
  final String eventId;
  final String code;
  @override
  List<Object?> get props => [eventId, code];
}
