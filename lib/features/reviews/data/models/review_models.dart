import '../../domain/entities/review_entities.dart';

String _s(Object? v) => v?.toString() ?? '';
int _i(Object? v) => (v as num?)?.toInt() ?? 0;
DateTime? _dt(Object? v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
String? _iso(DateTime? d) => d?.toUtc().toIso8601String();
Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};

class ReviewModel {
  const ReviewModel(this.review);
  final Review review;

  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
    Review(
      id: _s(j['id'] ?? j['_id']),
      rating: _i(j['rating']),
      comment: _s(j['comment']),
      tags: [
        for (final t in (j['tags'] as List<dynamic>? ?? const [])) t.toString(),
      ],
      authorName: _s(j['authorName']),
      createdAt: _dt(j['createdAt']),
      ownerReply: _s(j['ownerReply']),
      ownerReplyAt: _dt(j['ownerReplyAt']),
      publishedAt: _dt(j['publishedAt']),
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': review.id,
    'rating': review.rating,
    'comment': review.comment,
    'tags': review.tags,
    'authorName': review.authorName,
    'createdAt': _iso(review.createdAt),
    'ownerReply': review.ownerReply,
    'ownerReplyAt': _iso(review.ownerReplyAt),
    'publishedAt': _iso(review.publishedAt),
  };

  factory ReviewModel.fromEntity(Review e) => ReviewModel(e);
  Review toEntity() => review;
}

class ReviewSummaryModel {
  const ReviewSummaryModel(this.summary);
  final ReviewSummary summary;

  factory ReviewSummaryModel.fromJson(Map<String, dynamic> j) {
    final stars = _m(j['stars']);
    return ReviewSummaryModel(
      ReviewSummary(
        avg: (j['avg'] as num?)?.toDouble() ?? 0,
        count: _i(j['count']),
        stars: [for (var n = 1; n <= 5; n++) _i(stars['$n'])],
        topTags: [
          for (final t in (j['topTags'] as List<dynamic>? ?? const []))
            if (t is Map<String, dynamic>)
              TagCount(_s(t['tag']), _i(t['count'])),
        ],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'avg': summary.avg,
    'count': summary.count,
    'stars': {for (var n = 1; n <= 5; n++) '$n': summary.stars[n - 1]},
    'topTags': [
      for (final t in summary.topTags) {'tag': t.tag, 'count': t.count},
    ],
  };

  factory ReviewSummaryModel.fromEntity(ReviewSummary e) =>
      ReviewSummaryModel(e);
  ReviewSummary toEntity() => summary;
}

class ReviewPageModel {
  const ReviewPageModel(this.page);
  final ReviewPage page;

  factory ReviewPageModel.fromJson(Map<String, dynamic> j) => ReviewPageModel(
    ReviewPage(
      items: [
        for (final r in (j['items'] as List<dynamic>? ?? const []))
          if (r is Map<String, dynamic>) ReviewModel.fromJson(r).toEntity(),
      ],
      summary: ReviewSummaryModel.fromJson(_m(j['summary'])).toEntity(),
      page: _i(j['page']) == 0 ? 1 : _i(j['page']),
      pages: _i(j['pages']) == 0 ? 1 : _i(j['pages']),
    ),
  );

  Map<String, dynamic> toJson() => {
    'items': [for (final r in page.items) ReviewModel(r).toJson()],
    'summary': ReviewSummaryModel(page.summary).toJson(),
    'page': page.page,
    'pages': page.pages,
  };

  factory ReviewPageModel.fromEntity(ReviewPage e) => ReviewPageModel(e);
  ReviewPage toEntity() => page;
}

class StayReviewStateModel {
  const StayReviewStateModel(this.state);
  final StayReviewState state;

  factory StayReviewStateModel.fromJson(Map<String, dynamic> j) {
    final mine = j['mine'];
    final theirs = j['theirs'];
    return StayReviewStateModel(
      StayReviewState(
        canReview: j['canReview'] == true,
        openUntil: _dt(j['openUntil']),
        mine: mine is Map<String, dynamic>
            ? ReviewModel.fromJson(mine).toEntity()
            : null,
        theirs: theirs is Map<String, dynamic>
            ? ReviewModel.fromJson(theirs).toEntity()
            : null,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'canReview': state.canReview,
    'openUntil': _iso(state.openUntil),
    'mine': state.mine == null ? null : ReviewModel(state.mine!).toJson(),
    'theirs': state.theirs == null ? null : ReviewModel(state.theirs!).toJson(),
  };

  factory StayReviewStateModel.fromEntity(StayReviewState e) =>
      StayReviewStateModel(e);
  StayReviewState toEntity() => state;
}

/// The body the server takes for any review.
Map<String, dynamic> reviewBody(ReviewDraft d) => {
  'rating': d.rating,
  if (d.comment.trim().isNotEmpty) 'comment': d.comment.trim(),
  'tags': d.tags,
};
