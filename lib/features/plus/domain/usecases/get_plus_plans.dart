import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/plus_entities.dart';
import '../repositories/plus_repository.dart';

class GetPlusPlans implements UseCase<List<PlusPlan>, NoParams> {
  const GetPlusPlans(this._r);
  final PlusRepository _r;
  @override
  Future<Either<Failure, List<PlusPlan>>> call(NoParams _) => _r.plans();
}
