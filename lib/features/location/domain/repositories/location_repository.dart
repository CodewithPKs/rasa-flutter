import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/user_location.dart';

abstract interface class LocationRepository {
  /// The location saved on this device, if any.
  Future<UserLocation?> saved();

  /// Ask for permission and read the GPS, snapped to the nearest live city.
  Future<Either<Failure, UserLocation>> detect();

  /// Persist on device and sync to the user's account (best effort).
  Future<Either<Failure, UserLocation>> save(UserLocation location);
}
