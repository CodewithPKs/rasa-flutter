import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/saved_place.dart';

/// Saved and recently opened places, kept on this phone only.
abstract interface class SavedRepository {
  Future<Either<Failure, PlaceShelf>> places();

  /// Saves [place], or removes it when it is already saved.
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place);

  /// Puts [place] first in the recent list.
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place);
}
