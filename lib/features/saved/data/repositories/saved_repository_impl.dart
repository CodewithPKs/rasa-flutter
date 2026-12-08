import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/saved_place.dart';
import '../../domain/repositories/saved_repository.dart';
import '../datasources/saved_local_data_source.dart';
import '../models/saved_place_model.dart';

class SavedRepositoryImpl implements SavedRepository {
  SavedRepositoryImpl({required SavedLocalDataSource local}) : _local = local;

  final SavedLocalDataSource _local;

  static const int maxRecent = 12;

  PlaceShelf _shelf() => PlaceShelf(
    saved: [for (final p in _local.saved()) p.toEntity()],
    recent: [for (final p in _local.recent()) p.toEntity()],
  );

  static List<SavedPlaceModel> _models(Iterable<SavedPlace> places) => [
    for (final p in places) SavedPlaceModel.fromEntity(p),
  ];

  Either<Failure, PlaceShelf> _result(bool written) => written
      ? Right(_shelf())
      : Left(Failure(message: 'The phone could not save this.'));

  @override
  Future<Either<Failure, PlaceShelf>> places() async => Right(_shelf());

  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) async {
    final saved = _shelf().saved;
    final rest = saved.where((p) => !p.isSameAs(place)).toList();
    final removed = rest.length != saved.length;
    return _result(
      await _local.writeSaved(_models(removed ? rest : [place, ...rest])),
    );
  }

  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) async {
    final rest = _shelf().recent.where((p) => !p.isSameAs(place));
    return _result(
      await _local.writeRecent(_models([place, ...rest].take(maxRecent))),
    );
  }
}
