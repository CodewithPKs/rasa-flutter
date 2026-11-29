part of 'chats_bloc.dart';

sealed class ChatsEvent {
  const ChatsEvent();
}

class ChatsRequested extends ChatsEvent {
  const ChatsRequested();
}
