import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/app_appearance.dart';
import '../repositories/appearance_repository.dart';

/// The look the user picked on this phone (the phone's own by default).
class GetAppearance implements UseCase<AppAppearance, NoParams> {
  const GetAppearance(this._repository);
  final AppearanceRepository _repository;

  @override
  Future<Either<Failure, AppAppearance>> call(NoParams params) =>
      _repository.current();
}

/// Saves the user's look on this phone.
class SetAppearance implements UseCase<Unit, AppAppearance> {
  const SetAppearance(this._repository);
  final AppearanceRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AppAppearance appearance) =>
      _repository.save(appearance);
}
