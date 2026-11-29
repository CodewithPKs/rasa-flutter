part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

class ChatOpened extends ChatEvent {
  const ChatOpened({required this.conversationId, required this.myUserId});
  final String conversationId;
  final String myUserId;
}

class ChatMessageSent extends ChatEvent {
  const ChatMessageSent(this.text);
  final String text;
}
