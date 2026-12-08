part of 'chat_bloc.dart';

enum ChatStatus { initial, loading, ready, failure }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.messages = const [],
    this.conversationId = '',
    this.myUserId = '',
    this.sending = false,
    this.failure,
    this.failTick = 0,
  });

  final ChatStatus status;
  final List<DatingMessage> messages;
  final String conversationId;
  final String myUserId;
  final bool sending;
  final Failure? failure;
  final int failTick;

  ChatState copyWith({
    ChatStatus? status,
    List<DatingMessage>? messages,
    String? conversationId,
    String? myUserId,
    bool? sending,
    Failure? Function()? failure,
    int? failTick,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      conversationId: conversationId ?? this.conversationId,
      myUserId: myUserId ?? this.myUserId,
      sending: sending ?? this.sending,
      failure: failure != null ? failure() : this.failure,
      failTick: failTick ?? this.failTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    messages,
    conversationId,
    myUserId,
    sending,
    failure,
    failTick,
  ];
}

const String _localPrefix = 'local-';

extension LocalMessage on DatingMessage {
  /// Shown at once, and not confirmed by the server yet.
  bool get isLocal => id.startsWith(_localPrefix);
}
