import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/domain/usecases/saved_usecases.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

/// Keeps saved and opened places in memory.
class FakeSavedRepository implements SavedRepository {
  PlaceShelf shelf = const PlaceShelf();

  SavedBloc bloc() => SavedBloc(
    getPlaces: GetSavedPlaces(this),
    toggle: ToggleSavedPlace(this),
    remember: RememberPlace(this),
  );

  @override
  Future<Either<Failure, PlaceShelf>> places() async => Right(shelf);

  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) async {
    final on = shelf.isSaved(place.kind, place.id);
    return Right(
      shelf = PlaceShelf(
        saved: [
          if (!on) place,
          ...shelf.saved.where((p) => !p.isSameAs(place)),
        ],
        recent: shelf.recent,
      ),
    );
  }

  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) async => Right(
    shelf = PlaceShelf(saved: shelf.saved, recent: [place, ...shelf.recent]),
  );
}
