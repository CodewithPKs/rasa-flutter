import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/review_entities.dart';
import '../repositories/reviews_repository.dart';

class PlaceReviewsParams {
  const PlaceReviewsParams(this.place, this.id, {this.page = 1});
  final ReviewPlace place;
  final String id;
  final int page;
}

class GetPlaceReviews implements UseCase<ReviewPage, PlaceReviewsParams> {
  const GetPlaceReviews(this._r);
  final ReviewsRepository _r;
  @override
  Future<Either<Failure, ReviewPage>> call(PlaceReviewsParams p) =>
      _r.placeReviews(p.place, p.id, page: p.page);
}

class SubmitReviewParams {
  const SubmitReviewParams(this.target, this.id, this.draft);
  final ReviewTarget target;
  final String id;
  final ReviewDraft draft;
}

class SubmitReview implements UseCase<Review, SubmitReviewParams> {
  const SubmitReview(this._r);
  final ReviewsRepository _r;
  @override
  Future<Either<Failure, Review>> call(SubmitReviewParams p) =>
      _r.submit(p.target, p.id, p.draft);
}
