import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/app_appearance.dart';
import '../../domain/repositories/appearance_repository.dart';
import '../datasources/appearance_local_data_source.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl({required AppearanceLocalDataSource local})
    : _local = local;

  final AppearanceLocalDataSource _local;

  @override
  Future<Either<Failure, AppAppearance>> current() async =>
      Right(_local.read());

  @override
  Future<Either<Failure, Unit>> save(AppAppearance appearance) async {
    final saved = await _local.save(appearance);
    return saved
        ? const Right(unit)
        : Left(Failure(message: 'The look could not be saved.'));
  }
}
