part of 'chats_bloc.dart';

sealed class ChatsEvent {
  const ChatsEvent();
}

class ChatsRequested extends ChatsEvent {
  const ChatsRequested();
}

class LikeBackPressed extends ChatsEvent {
  const LikeBackPressed(this.profile);
  final DiscoverProfile profile;
}

class LikerPassed extends ChatsEvent {
  const LikerPassed(this.userId);
  final String userId;
}
