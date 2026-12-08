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

/// Look for new messages, quietly. The page adds it while it is open and in
/// the foreground.
class ChatRefreshed extends ChatEvent {
  const ChatRefreshed();
}
