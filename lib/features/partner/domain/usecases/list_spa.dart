import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../repositories/partner_repository.dart';

class ListSpa implements UseCase<Unit, ListSpaInput> {
  const ListSpa(this._r);
  final PartnerRepository _r;
  @override
  Future<Either<Failure, Unit>> call(ListSpaInput input) => _r.listSpa(input);
}
