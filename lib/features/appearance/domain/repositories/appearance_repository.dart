import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/app_appearance.dart';

/// How the app looks, chosen on this phone.
abstract interface class AppearanceRepository {
  Future<Either<Failure, AppAppearance>> current();

  Future<Either<Failure, Unit>> save(AppAppearance appearance);
}
