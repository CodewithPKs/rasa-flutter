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
    this.refreshing = false,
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

  /// One-shot: a like-back or a pull to refresh failed ([failure] says why).
  final int noticeTick;

  /// A load is running, with or without a list already on screen.
  final bool refreshing;

  /// Matched, but nobody has written yet.
  List<MatchSummary> get newMatches {
    final started = {
      for (final c in conversations)
        if (c.lastText.isNotEmpty) c.id,
    };
    return [
      for (final m in matches)
        if (!started.contains(m.conversationId)) m,
    ];
  }

  /// The chats to list under [newMatches]: every one with a message in it,
  /// and any that has no portrait above to open it from.
  List<DatingConversation> get activeConversations {
    final above = {for (final m in newMatches) m.conversationId};
    return [
      for (final c in conversations)
        if (c.unread > 0 || !above.contains(c.id)) c,
    ];
  }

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
    bool? refreshing,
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
      refreshing: refreshing ?? this.refreshing,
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
    refreshing,
  ];
}
