import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/user_location.dart';
import '../../domain/failures/location_failures.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/device_location_source.dart';
import '../datasources/location_local_data_source.dart';
import '../datasources/location_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl({
    required DeviceLocationSource device,
    required LocationLocalDataSource local,
    required LocationRemoteDataSource remote,
  }) : _device = device,
       _local = local,
       _remote = remote;

  final DeviceLocationSource _device;
  final LocationLocalDataSource _local;
  final LocationRemoteDataSource _remote;

  @override
  Future<UserLocation?> saved() async => _local.read();

  @override
  Future<Either<Failure, UserLocation>> detect() async {
    try {
      final fix = await _device.current();
      return Right(UserLocation.fromGps(fix.lat, fix.lng));
    } on LocationPermissionException catch (e) {
      return Left(LocationPermissionFailure(permanently: e.permanently));
    } on LocationServiceOffException {
      return Left(LocationServiceOffFailure());
    } on LocationUnavailableException {
      return Left(LocationUnavailableFailure());
    }
  }

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async {
    await _local.write(location);
    // The device copy drives the app; the account copy is best effort so a
    // flaky network never blocks someone from browsing.
    try {
      await _remote.sync(location);
    } catch (_) {}
    return Right(location);
  }
}
