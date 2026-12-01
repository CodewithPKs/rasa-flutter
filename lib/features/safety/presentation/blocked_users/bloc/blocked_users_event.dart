part of 'blocked_users_bloc.dart';

sealed class BlockedUsersEvent {
  const BlockedUsersEvent();
}

class BlockedUsersOpened extends BlockedUsersEvent {
  const BlockedUsersOpened();
}

class UnblockPressed extends BlockedUsersEvent {
  const UnblockPressed(this.userId);
  final String userId;
}
