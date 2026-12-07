import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_language.dart';

/// The language the app speaks, chosen on this phone.
abstract class LanguageRepository {
  Future<Either<Failure, AppLanguage>> current();

  Future<Either<Failure, Unit>> save(AppLanguage language);
}
