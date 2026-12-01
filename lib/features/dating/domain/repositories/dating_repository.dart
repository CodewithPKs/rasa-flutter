import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/dating_entities.dart';

abstract interface class DatingRepository {
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city});
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  });
  Future<Either<Failure, List<MatchSummary>>> matches();
  Future<Either<Failure, List<DatingConversation>>> conversations();
  Future<Either<Failure, List<DatingMessage>>> messages(
    String conversationId,
    String myUserId,
  );
  Future<Either<Failure, DatingMessage>> sendMessage(
    String conversationId,
    String text,
  );
  Future<Either<Failure, Unit>> markRead(String conversationId);

  /// People who liked me and I haven't answered yet — free for everyone.
  Future<Either<Failure, List<DiscoverProfile>>> likedMe();

  /// Rasa Plus: bring back the last person I passed on.
  Future<Either<Failure, DiscoverProfile?>> rewind();

  Future<Either<Failure, SwipeLimits>> limits();
}
