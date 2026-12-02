part of 'notifications_bloc.dart';

enum NotificationsStatus { initial, loading, ready, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.unread = 0,
    this.failure,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final int unread;
  final Failure? failure;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    int? unread,
    Failure? Function()? failure,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    unread: unread ?? this.unread,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, items, unread, failure];
}
