import 'package:equatable/equatable.dart';

/// A tag people can pick when reviewing. [slug] is what the server stores;
/// the words for it come from `context.l10n.reviews.tag(slug)`.
class ReviewTag extends Equatable {
  const ReviewTag(this.slug);
  final String slug;
  @override
  List<Object?> get props => [slug];
}

const kSpaReviewTags = <ReviewTag>[
  ReviewTag('clean'),
  ReviewTag('skilled'),
  ReviewTag('on_time'),
  ReviewTag('relaxing'),
  ReviewTag('value'),
  ReviewTag('friendly'),
];

const kStayReviewTags = <ReviewTag>[
  ReviewTag('clean'),
  ReviewTag('as_described'),
  ReviewTag('great_host'),
  ReviewTag('safe_area'),
  ReviewTag('quiet'),
  ReviewTag('value'),
];

const kGuestReviewTags = <ReviewTag>[
  ReviewTag('respectful'),
  ReviewTag('tidy'),
  ReviewTag('followed_rules'),
  ReviewTag('communicative'),
];

/// What is being reviewed, which decides the tags and where it is sent.
enum ReviewTarget {
  /// A spa visit, by the customer (the id is the booking).
  spaVisit,

  /// A finished stay, by the guest (the id is the trip).
  stay,

  /// A guest, by the host (the id is the host's booking).
  guest;

  List<ReviewTag> get tags => switch (this) {
    ReviewTarget.spaVisit => kSpaReviewTags,
    ReviewTarget.stay => kStayReviewTags,
    ReviewTarget.guest => kGuestReviewTags,
  };

  /// Stay reviews stay hidden until the other side reviews too.
  bool get doubleBlind => this != ReviewTarget.spaVisit;
}

/// Whose reviews a list shows.
enum ReviewPlace { spa, stay }

/// Whether [slug] is one of [target]'s tags, or of any list when [target]
/// is null. An unknown slug is shown as it is.
bool isKnownReviewTag(String slug, {ReviewTarget? target}) =>
    (target == null ? ReviewTarget.values : [target]).any(
      (t) => t.tags.any((tag) => tag.slug == slug),
    );

class Review extends Equatable {
  const Review({
    required this.id,
    required this.rating,
    this.comment = '',
    this.tags = const [],
    this.authorName = '',
    this.createdAt,
    this.ownerReply = '',
    this.ownerReplyAt,
    this.publishedAt,
  });

  final String id;
  final int rating;
  final String comment;
  final List<String> tags;
  final String authorName;
  final DateTime? createdAt;

  /// The spa's public answer (spa reviews only).
  final String ownerReply;
  final DateTime? ownerReplyAt;

  /// Stay reviews: null while hidden under the both-sides rule.
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [
    id,
    rating,
    comment,
    tags,
    authorName,
    createdAt,
    ownerReply,
    ownerReplyAt,
    publishedAt,
  ];
}

class TagCount extends Equatable {
  const TagCount(this.tag, this.count);
  final String tag;
  final int count;
  @override
  List<Object?> get props => [tag, count];
}

/// A place's reviews at a glance.
class ReviewSummary extends Equatable {
  const ReviewSummary({
    this.avg = 0,
    this.count = 0,
    this.stars = const [0, 0, 0, 0, 0],
    this.topTags = const [],
  });
  final double avg;
  final int count;

  /// How many reviews gave 1★ … 5★ (index 0 is 1★).
  final List<int> stars;
  final List<TagCount> topTags;

  @override
  List<Object?> get props => [avg, count, stars, topTags];
}

class ReviewPage extends Equatable {
  const ReviewPage({
    this.items = const [],
    this.summary = const ReviewSummary(),
    this.page = 1,
    this.pages = 1,
  });
  final List<Review> items;
  final ReviewSummary summary;
  final int page;
  final int pages;
  bool get hasMore => page < pages;
  @override
  List<Object?> get props => [items, summary, page, pages];
}

/// Where a finished stay's reviews stand, from one side's point of view.
class StayReviewState extends Equatable {
  const StayReviewState({
    this.canReview = false,
    this.openUntil,
    this.mine,
    this.theirs,
  });
  final bool canReview;
  final DateTime? openUntil;

  /// What I wrote (hidden from them until they review or time runs out).
  final Review? mine;

  /// What they wrote about me, once it is public.
  final Review? theirs;

  @override
  List<Object?> get props => [canReview, openUntil, mine, theirs];
}

/// What the person is writing.
class ReviewDraft extends Equatable {
  const ReviewDraft({this.rating = 0, this.comment = '', this.tags = const []});
  final int rating;
  final String comment;
  final List<String> tags;
  bool get isValid => rating >= 1 && rating <= 5;
  @override
  List<Object?> get props => [rating, comment, tags];
}
