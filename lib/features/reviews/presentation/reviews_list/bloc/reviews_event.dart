part of 'reviews_bloc.dart';

sealed class ReviewsEvent {
  const ReviewsEvent();
}

class ReviewsRequested extends ReviewsEvent {
  const ReviewsRequested(this.place, this.id);
  final ReviewPlace place;
  final String id;
}

class ReviewsMoreRequested extends ReviewsEvent {
  const ReviewsMoreRequested();
}
