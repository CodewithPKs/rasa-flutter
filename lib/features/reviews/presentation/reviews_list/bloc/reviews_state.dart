part of 'reviews_bloc.dart';

enum ReviewsStatus { initial, loading, ready, failure }

class ReviewsState extends Equatable {
  const ReviewsState({
    this.place = ReviewPlace.spa,
    this.id = '',
    this.status = ReviewsStatus.initial,
    this.items = const [],
    this.summary = const ReviewSummary(),
    this.page = 1,
    this.pages = 1,
    this.loadingMore = false,
    this.failure,
  });

  final ReviewPlace place;
  final String id;
  final ReviewsStatus status;
  final List<Review> items;
  final ReviewSummary summary;
  final int page;
  final int pages;
  final bool loadingMore;
  final Failure? failure;

  bool get hasMore => page < pages;

  ReviewsState copyWith({
    ReviewsStatus? status,
    List<Review>? items,
    ReviewSummary? summary,
    int? page,
    int? pages,
    bool? loadingMore,
    Failure? Function()? failure,
  }) {
    return ReviewsState(
      place: place,
      id: id,
      status: status ?? this.status,
      items: items ?? this.items,
      summary: summary ?? this.summary,
      page: page ?? this.page,
      pages: pages ?? this.pages,
      loadingMore: loadingMore ?? this.loadingMore,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    place,
    id,
    status,
    items,
    summary,
    page,
    pages,
    loadingMore,
    failure,
  ];
}
