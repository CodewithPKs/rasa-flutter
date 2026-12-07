import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../repositories/language_repository.dart';

/// The language the user picked on this phone (English by default).
class GetAppLanguage implements UseCase<AppLanguage, NoParams> {
  const GetAppLanguage(this._repository);
  final LanguageRepository _repository;

  @override
  Future<Either<Failure, AppLanguage>> call(NoParams params) =>
      _repository.current();
}

/// Saves the user's language on this phone.
class SetAppLanguage implements UseCase<Unit, AppLanguage> {
  const SetAppLanguage(this._repository);
  final LanguageRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AppLanguage language) =>
      _repository.save(language);
}
