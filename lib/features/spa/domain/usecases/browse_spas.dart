import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/spa.dart';
import '../repositories/spa_repository.dart';

class BrowseSpas implements UseCase<List<Spa>, BrowseSpasParams> {
  const BrowseSpas(this._repository);

  final SpaRepository _repository;

  @override
  Future<Either<Failure, List<Spa>>> call(BrowseSpasParams params) {
    return _repository.browse(
      city: params.city,
      query: params.query,
      lng: params.lng,
      lat: params.lat,
    );
  }
}

class BrowseSpasParams extends Equatable {
  const BrowseSpasParams({this.city, this.query, this.lng, this.lat});
  final String? city;
  final String? query;
  final double? lng;
  final double? lat;

  @override
  List<Object?> get props => [city, query, lng, lat];
}
