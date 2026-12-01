import 'package:equatable/equatable.dart';

class ProfilePrompt extends Equatable {
  const ProfilePrompt({required this.question, required this.answer});
  final String question;
  final String answer;
  @override
  List<Object?> get props => [question, answer];
}

/// A card in the swipe deck. Photos are already blanked by the server when the
/// owner chose to hide them until a match.
class DiscoverProfile extends Equatable {
  const DiscoverProfile({
    required this.userId,
    required this.name,
    this.age,
    this.job = '',
    this.bio = '',
    this.photos = const [],
    this.prompts = const [],
    this.interests = const [],
    this.verified = false,
    this.superLike = false,
  });

  final String userId;
  final String name;
  final int? age;
  final String job;
  final String bio;
  final List<String> photos; // urls
  final List<ProfilePrompt> prompts;
  final List<String> interests;

  /// Passed a live selfie check by a person at Rasa.
  final bool verified;

  /// In "Likes you": they sent a super like.
  final bool superLike;

  bool get photosHidden => photos.isEmpty;
  String? get firstPhoto => photos.isEmpty ? null : photos.first;

  @override
  List<Object?> get props => [userId, name, age, photos, verified, superLike];
}

/// Today's likes left (null = unlimited with Rasa Plus).
class SwipeLimits extends Equatable {
  const SwipeLimits({
    required this.plus,
    this.likesLeft,
    required this.superLikesLeft,
  });
  final bool plus;
  final int? likesLeft;
  final int superLikesLeft;
  @override
  List<Object?> get props => [plus, likesLeft, superLikesLeft];
}

/// Result of a like/super-like: whether it made a match + the conversation.
class MatchResult extends Equatable {
  const MatchResult({required this.matched, this.conversationId});
  final bool matched;
  final String? conversationId;
  @override
  List<Object?> get props => [matched, conversationId];
}

/// A match shown in the "new matches" row.
class MatchSummary extends Equatable {
  const MatchSummary({
    required this.id,
    this.conversationId,
    required this.name,
    this.photo,
    this.otherUserId = '',
  });
  final String id;
  final String? conversationId;
  final String name;
  final String? photo;

  /// The person matched with (for report / block from their chat).
  final String otherUserId;
  @override
  List<Object?> get props => [id, conversationId, name, otherUserId];
}

/// A row in the chat list.
class DatingConversation extends Equatable {
  const DatingConversation({
    required this.id,
    required this.lastText,
    this.unread = 0,
  });
  final String id;
  final String lastText;
  final int unread;
  @override
  List<Object?> get props => [id, lastText, unread];
}

/// A single chat message.
class DatingMessage extends Equatable {
  const DatingMessage({
    required this.id,
    required this.fromMe,
    required this.text,
  });
  final String id;
  final bool fromMe;
  final String text;
  @override
  List<Object?> get props => [id, fromMe, text];
}
