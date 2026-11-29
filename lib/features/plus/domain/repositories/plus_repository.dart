import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/plus_entities.dart';

abstract interface class PlusRepository {
  Future<Either<Failure, List<PlusPlan>>> plans();
}
