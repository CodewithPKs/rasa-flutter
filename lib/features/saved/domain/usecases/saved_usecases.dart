import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/saved_place.dart';
import '../repositories/saved_repository.dart';

class GetSavedPlaces implements UseCase<PlaceShelf, NoParams> {
  const GetSavedPlaces(this._repository);
  final SavedRepository _repository;

  @override
  Future<Either<Failure, PlaceShelf>> call(NoParams params) =>
      _repository.places();
}

/// Saves a place, or removes it when it is already saved.
class ToggleSavedPlace implements UseCase<PlaceShelf, SavedPlace> {
  const ToggleSavedPlace(this._repository);
  final SavedRepository _repository;

  @override
  Future<Either<Failure, PlaceShelf>> call(SavedPlace place) =>
      _repository.toggle(place);
}

/// Notes that the user opened a place.
class RememberPlace implements UseCase<PlaceShelf, SavedPlace> {
  const RememberPlace(this._repository);
  final SavedRepository _repository;

  @override
  Future<Either<Failure, PlaceShelf>> call(SavedPlace place) =>
      _repository.remember(place);
}
