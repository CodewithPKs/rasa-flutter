part of 'chats_bloc.dart';

sealed class ChatsEvent {
  const ChatsEvent();
}

class ChatsRequested extends ChatsEvent {
  const ChatsRequested({this.quiet = false});

  /// Nobody asked for it (a chat was closed, the tab came back): don't
  /// mention it when it fails.
  final bool quiet;
}

class LikeBackPressed extends ChatsEvent {
  const LikeBackPressed(this.profile);
  final DiscoverProfile profile;
}

class LikerPassed extends ChatsEvent {
  const LikerPassed(this.userId);
  final String userId;
}
