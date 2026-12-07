import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_language.dart';

import '../../domain/repositories/language_repository.dart';
import '../datasources/language_local_data_source.dart';

class LanguageRepositoryImpl implements LanguageRepository {
  LanguageRepositoryImpl({required LanguageLocalDataSource local})
    : _local = local;

  final LanguageLocalDataSource _local;

  @override
  Future<Either<Failure, AppLanguage>> current() async => Right(_local.read());

  @override
  Future<Either<Failure, Unit>> save(AppLanguage language) async {
    final saved = await _local.save(language);
    return saved
        ? const Right(unit)
        : Left(Failure(message: 'The language could not be saved.'));
  }
}
