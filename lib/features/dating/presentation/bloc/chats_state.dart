part of 'chats_bloc.dart';

enum ChatsStatus { initial, loading, ready, failure }

class ChatsState extends Equatable {
  const ChatsState({
    this.status = ChatsStatus.initial,
    this.matches = const [],
    this.conversations = const [],
    this.failure,
  });

  final ChatsStatus status;
  final List<MatchSummary> matches;
  final List<DatingConversation> conversations;
  final Failure? failure;

  ChatsState copyWith({
    ChatsStatus? status,
    List<MatchSummary>? matches,
    List<DatingConversation>? conversations,
    Failure? Function()? failure,
  }) {
    return ChatsState(
      status: status ?? this.status,
      matches: matches ?? this.matches,
      conversations: conversations ?? this.conversations,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, matches, conversations, failure];
}
