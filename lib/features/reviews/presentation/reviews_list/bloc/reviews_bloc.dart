import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../../domain/entities/review_entities.dart';
import '../../../domain/usecases/reviews_usecases.dart';

part 'reviews_event.dart';
part 'reviews_state.dart';

/// A spa's or home's reviews, a page at a time.
class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  ReviewsBloc({required GetPlaceReviews getPlaceReviews})
    : _get = getPlaceReviews,
      super(const ReviewsState()) {
    on<ReviewsRequested>(_onRequested);
    on<ReviewsMoreRequested>(_onMore);
  }

  final GetPlaceReviews _get;

  Future<void> _onRequested(
    ReviewsRequested e,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsState(place: e.place, id: e.id, status: ReviewsStatus.loading));
    final res = await _get(PlaceReviewsParams(e.place, e.id));
    res.match(
      (f) =>
          emit(state.copyWith(status: ReviewsStatus.failure, failure: () => f)),
      (p) => emit(
        state.copyWith(
          status: ReviewsStatus.ready,
          items: p.items,
          summary: p.summary,
          page: p.page,
          pages: p.pages,
        ),
      ),
    );
  }

  Future<void> _onMore(
    ReviewsMoreRequested e,
    Emitter<ReviewsState> emit,
  ) async {
    if (!state.hasMore || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true));
    final res = await _get(
      PlaceReviewsParams(state.place, state.id, page: state.page + 1),
    );
    res.match(
      (f) => emit(state.copyWith(loadingMore: false)),
      (p) => emit(
        state.copyWith(
          loadingMore: false,
          items: [...state.items, ...p.items],
          page: p.page,
          pages: p.pages,
        ),
      ),
    );
  }
}
