part of 'notifications_bloc.dart';

enum NotificationsStatus { initial, loading, ready, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.unread = 0,
    this.failure,
    this.refreshing = false,
    this.noticeTick = 0,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final int unread;
  final Failure? failure;

  /// The inbox is loading, with or without a list already on screen.
  final bool refreshing;

  /// One-shot: a pull to refresh failed ([failure] says why).
  final int noticeTick;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    int? unread,
    Failure? Function()? failure,
    bool? refreshing,
    int? noticeTick,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    unread: unread ?? this.unread,
    failure: failure != null ? failure() : this.failure,
    refreshing: refreshing ?? this.refreshing,
    noticeTick: noticeTick ?? this.noticeTick,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    unread,
    failure,
    refreshing,
    noticeTick,
  ];
}
