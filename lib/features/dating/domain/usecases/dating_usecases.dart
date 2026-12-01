import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/dating_entities.dart';
import '../repositories/dating_repository.dart';

class GetDatingFeed implements UseCase<List<DiscoverProfile>, FeedParams> {
  const GetDatingFeed(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, List<DiscoverProfile>>> call(FeedParams p) =>
      _r.feed(city: p.city);
}

/// People from [city] come first; everyone else after.
class FeedParams {
  const FeedParams({this.city});
  final String? city;
}

class SwipeProfile implements UseCase<MatchResult, SwipeParams> {
  const SwipeProfile(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, MatchResult>> call(SwipeParams p) =>
      _r.swipe(toUser: p.toUser, type: p.type);
}

class SwipeParams extends Equatable {
  const SwipeParams({required this.toUser, required this.type});
  final String toUser;
  final String type; // like | super_like | pass
  @override
  List<Object?> get props => [toUser, type];
}

class GetDatingMatches implements UseCase<List<MatchSummary>, NoParams> {
  const GetDatingMatches(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, List<MatchSummary>>> call(NoParams _) => _r.matches();
}

class GetDatingConversations
    implements UseCase<List<DatingConversation>, NoParams> {
  const GetDatingConversations(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, List<DatingConversation>>> call(NoParams _) =>
      _r.conversations();
}

class GetDatingMessages
    implements UseCase<List<DatingMessage>, MessagesParams> {
  const GetDatingMessages(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, List<DatingMessage>>> call(MessagesParams p) =>
      _r.messages(p.conversationId, p.myUserId);
}

class MessagesParams extends Equatable {
  const MessagesParams({required this.conversationId, required this.myUserId});
  final String conversationId;
  final String myUserId;
  @override
  List<Object?> get props => [conversationId, myUserId];
}

class SendDatingMessage implements UseCase<DatingMessage, SendParams> {
  const SendDatingMessage(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, DatingMessage>> call(SendParams p) =>
      _r.sendMessage(p.conversationId, p.text);
}

class SendParams extends Equatable {
  const SendParams({required this.conversationId, required this.text});
  final String conversationId;
  final String text;
  @override
  List<Object?> get props => [conversationId, text];
}

class MarkConversationRead implements UseCase<Unit, String> {
  const MarkConversationRead(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, Unit>> call(String conversationId) =>
      _r.markRead(conversationId);
}

/// People who liked me (free — seeing a person is never a paid unlock).
class GetLikedMe implements UseCase<List<DiscoverProfile>, NoParams> {
  const GetLikedMe(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, List<DiscoverProfile>>> call(NoParams _) =>
      _r.likedMe();
}

/// Rasa Plus: undo the last pass.
class RewindSwipe implements UseCase<DiscoverProfile?, NoParams> {
  const RewindSwipe(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, DiscoverProfile?>> call(NoParams _) => _r.rewind();
}

class GetSwipeLimits implements UseCase<SwipeLimits, NoParams> {
  const GetSwipeLimits(this._r);
  final DatingRepository _r;
  @override
  Future<Either<Failure, SwipeLimits>> call(NoParams _) => _r.limits();
}
