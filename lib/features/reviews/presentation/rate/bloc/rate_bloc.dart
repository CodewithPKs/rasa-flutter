import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../../domain/entities/review_entities.dart';
import '../../../domain/usecases/reviews_usecases.dart';

part 'rate_event.dart';
part 'rate_state.dart';

/// Writing one review: stars, tags, a few words, send.
class RateBloc extends Bloc<RateEvent, RateState> {
  RateBloc({required SubmitReview submitReview})
    : _submit = submitReview,
      super(const RateState()) {
    on<RateStarted>((e, emit) => emit(RateState(target: e.target, id: e.id)));
    on<RateStarred>(
      (e, emit) => emit(
        state.copyWith(rating: e.rating.clamp(1, 5), failure: () => null),
      ),
    );
    on<RateTagToggled>((e, emit) {
      final tags = [...state.tags];
      tags.contains(e.slug) ? tags.remove(e.slug) : tags.add(e.slug);
      emit(state.copyWith(tags: tags, failure: () => null));
    });
    on<RateCommentChanged>(
      (e, emit) =>
          emit(state.copyWith(comment: e.comment, failure: () => null)),
    );
    on<RateSubmitted>(_onSubmitted);
  }

  final SubmitReview _submit;

  Future<void> _onSubmitted(RateSubmitted e, Emitter<RateState> emit) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(submitting: true, failure: () => null));
    final res = await _submit(
      SubmitReviewParams(
        state.target,
        state.id,
        ReviewDraft(
          rating: state.rating,
          comment: state.comment,
          tags: state.tags,
        ),
      ),
    );
    res.match(
      (f) => emit(state.copyWith(submitting: false, failure: () => f)),
      (r) => emit(
        state.copyWith(
          submitting: false,
          saved: () => r,
          savedTick: state.savedTick + 1,
        ),
      ),
    );
  }
}
