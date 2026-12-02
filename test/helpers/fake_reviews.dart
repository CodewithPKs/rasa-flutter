import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';

final kTestReview = Review(
  id: 'r1',
  rating: 5,
  comment: 'Calm place, great therapist',
  tags: const ['clean', 'skilled'],
  authorName: 'Priya',
  createdAt: DateTime(2026, 12, 1, 10),
  ownerReply: 'Thank you, come again!',
);

/// In-memory [ReviewsRepository]: four reviews over two pages by default.
class FakeReviewsRepository implements ReviewsRepository {
  ReviewPage first = ReviewPage(
    items: [
      kTestReview,
      Review(
        id: 'r2',
        rating: 4,
        authorName: 'Aman',
        createdAt: DateTime(2026, 11, 30),
      ),
      Review(
        id: 'r3',
        rating: 4,
        authorName: 'Neha',
        createdAt: DateTime(2026, 11, 29),
      ),
    ],
    summary: const ReviewSummary(
      avg: 4.3,
      count: 4,
      stars: [0, 0, 1, 2, 1],
      topTags: [TagCount('clean', 3), TagCount('skilled', 2)],
    ),
    page: 1,
    pages: 2,
  );
  ReviewPage second = ReviewPage(
    items: [
      Review(
        id: 'r4',
        rating: 3,
        authorName: 'Ravi',
        createdAt: DateTime(2026, 11, 20),
      ),
    ],
    summary: const ReviewSummary(avg: 4.3, count: 4),
    page: 2,
    pages: 2,
  );
  Failure? listFailure;
  Failure? submitFailure;

  /// What was sent: "target:id:rating:tags".
  final List<String> submitted = [];

  @override
  Future<Either<Failure, ReviewPage>> placeReviews(
    ReviewPlace place,
    String id, {
    int page = 1,
  }) async {
    if (listFailure != null) return Left(listFailure!);
    return Right(page == 1 ? first : second);
  }

  @override
  Future<Either<Failure, Review>> submit(
    ReviewTarget target,
    String id,
    ReviewDraft draft,
  ) async {
    submitted.add('${target.name}:$id:${draft.rating}:${draft.tags.join(',')}');
    if (submitFailure != null) return Left(submitFailure!);
    return Right(
      Review(
        id: 'new',
        rating: draft.rating,
        comment: draft.comment,
        tags: draft.tags,
        authorName: 'Me',
        createdAt: DateTime(2026, 12, 2),
      ),
    );
  }
}
