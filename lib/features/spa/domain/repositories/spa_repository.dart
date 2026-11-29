import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/spa.dart';

abstract interface class SpaRepository {
  /// Licensed, active spas in a city — nearest first when [lng]/[lat] are given.
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  });
}
