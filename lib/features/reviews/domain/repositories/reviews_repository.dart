import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/review_entities.dart';

abstract interface class ReviewsRepository {
  /// A spa's or home's public reviews, newest first, with the summary.
  Future<Either<Failure, ReviewPage>> placeReviews(
    ReviewPlace place,
    String id, {
    int page = 1,
  });

  /// Sends a review. [id] is the booking, trip or host booking.
  Future<Either<Failure, Review>> submit(
    ReviewTarget target,
    String id,
    ReviewDraft draft,
  );
}
