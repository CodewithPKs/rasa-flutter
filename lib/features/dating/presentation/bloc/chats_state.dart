part of 'chats_bloc.dart';

enum ChatsStatus { initial, loading, ready, failure }

class ChatsState extends Equatable {
  const ChatsState({
    this.status = ChatsStatus.initial,
    this.matches = const [],
    this.conversations = const [],
    this.failure,
    this.likedMe = const [],
    this.openChat,
    this.openChatTick = 0,
    this.noticeTick = 0,
  });

  final ChatsStatus status;
  final List<MatchSummary> matches;
  final List<DatingConversation> conversations;
  final Failure? failure;

  /// "Likes you" — people waiting for an answer. Free for everyone.
  final List<DiscoverProfile> likedMe;

  /// One-shot: liking back made a match; open this chat.
  final MatchSummary? openChat;
  final int openChatTick;

  /// One-shot: a like-back failed ([failure] says why).
  final int noticeTick;

  /// The match behind a conversation (name, photo, who to report).
  MatchSummary? matchFor(String conversationId) {
    for (final m in matches) {
      if (m.conversationId == conversationId) return m;
    }
    return null;
  }

  ChatsState copyWith({
    ChatsStatus? status,
    List<MatchSummary>? matches,
    List<DatingConversation>? conversations,
    Failure? Function()? failure,
    List<DiscoverProfile>? likedMe,
    MatchSummary? Function()? openChat,
    int? openChatTick,
    int? noticeTick,
  }) {
    return ChatsState(
      status: status ?? this.status,
      matches: matches ?? this.matches,
      conversations: conversations ?? this.conversations,
      failure: failure != null ? failure() : this.failure,
      likedMe: likedMe ?? this.likedMe,
      openChat: openChat != null ? openChat() : this.openChat,
      openChatTick: openChatTick ?? this.openChatTick,
      noticeTick: noticeTick ?? this.noticeTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    matches,
    conversations,
    failure,
    likedMe,
    openChat,
    openChatTick,
    noticeTick,
  ];
}
