import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/user_location.dart';
import '../repositories/location_repository.dart';

class GetSavedLocation implements UseCase<UserLocation?, NoParams> {
  const GetSavedLocation(this._r);
  final LocationRepository _r;
  @override
  Future<Either<Failure, UserLocation?>> call(NoParams _) async =>
      Right(await _r.saved());
}

class DetectLocation implements UseCase<UserLocation, NoParams> {
  const DetectLocation(this._r);
  final LocationRepository _r;
  @override
  Future<Either<Failure, UserLocation>> call(NoParams _) => _r.detect();
}

class SaveLocation implements UseCase<UserLocation, UserLocation> {
  const SaveLocation(this._r);
  final LocationRepository _r;
  @override
  Future<Either<Failure, UserLocation>> call(UserLocation location) =>
      _r.save(location);
}
