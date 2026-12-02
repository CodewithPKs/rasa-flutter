part of 'rate_bloc.dart';

class RateState extends Equatable {
  const RateState({
    this.target = ReviewTarget.spaVisit,
    this.id = '',
    this.rating = 0,
    this.tags = const [],
    this.comment = '',
    this.submitting = false,
    this.failure,
    this.saved,
    this.savedTick = 0,
  });

  final ReviewTarget target;
  final String id;
  final int rating;
  final List<String> tags;
  final String comment;
  final bool submitting;

  /// Why the server said no (its own words).
  final Failure? failure;

  /// One-shot: the review the server kept; [savedTick] changes every time.
  final Review? saved;
  final int savedTick;

  bool get canSubmit => rating >= 1 && !submitting && id.isNotEmpty;

  RateState copyWith({
    int? rating,
    List<String>? tags,
    String? comment,
    bool? submitting,
    Failure? Function()? failure,
    Review? Function()? saved,
    int? savedTick,
  }) {
    return RateState(
      target: target,
      id: id,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      comment: comment ?? this.comment,
      submitting: submitting ?? this.submitting,
      failure: failure != null ? failure() : this.failure,
      saved: saved != null ? saved() : this.saved,
      savedTick: savedTick ?? this.savedTick,
    );
  }

  @override
  List<Object?> get props => [
    target,
    id,
    rating,
    tags,
    comment,
    submitting,
    failure,
    saved,
    savedTick,
  ];
}
