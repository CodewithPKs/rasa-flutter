part of 'notifications_bloc.dart';

sealed class NotificationsEvent {
  const NotificationsEvent();
}

/// Refresh only the unread count (the bell's badge).
class NotificationsBadgeRequested extends NotificationsEvent {
  const NotificationsBadgeRequested();
}

class NotificationsOpened extends NotificationsEvent {
  const NotificationsOpened();
}

class NotificationsAllRead extends NotificationsEvent {
  const NotificationsAllRead();
}

class NotificationRead extends NotificationsEvent {
  const NotificationRead(this.id);
  final String id;
}
