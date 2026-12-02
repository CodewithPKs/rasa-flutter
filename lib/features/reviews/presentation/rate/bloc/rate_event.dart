part of 'rate_bloc.dart';

sealed class RateEvent {
  const RateEvent();
}

/// What is being reviewed: a booking, a trip or a host's booking.
class RateStarted extends RateEvent {
  const RateStarted(this.target, this.id);
  final ReviewTarget target;
  final String id;
}

class RateStarred extends RateEvent {
  const RateStarred(this.rating);
  final int rating;
}

class RateTagToggled extends RateEvent {
  const RateTagToggled(this.slug);
  final String slug;
}

class RateCommentChanged extends RateEvent {
  const RateCommentChanged(this.comment);
  final String comment;
}

class RateSubmitted extends RateEvent {
  const RateSubmitted();
}
