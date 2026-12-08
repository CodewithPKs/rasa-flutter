import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/notification_usecases.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// The bell (unread count) and the inbox behind it.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required GetInbox getInbox,
    required GetUnreadCount getUnread,
    required MarkNotificationsRead markRead,
  }) : _inbox = getInbox,
       _unread = getUnread,
       _markRead = markRead,
       super(const NotificationsState()) {
    on<NotificationsBadgeRequested>((e, emit) async {
      final res = await _unread(const NoParams());
      res.match((_) {}, (n) => emit(state.copyWith(unread: n)));
    });
    on<NotificationsOpened>(_onOpened);
    on<NotificationsAllRead>((e, emit) async {
      final res = await _markRead(null);
      res.match(
        (_) {},
        (n) => emit(
          state.copyWith(
            unread: n,
            items: [for (final x in state.items) _asRead(x)],
          ),
        ),
      );
    });
    on<NotificationRead>((e, emit) async {
      emit(
        state.copyWith(
          items: [for (final x in state.items) x.id == e.id ? _asRead(x) : x],
        ),
      );
      final res = await _markRead(e.id);
      res.match((_) {}, (n) => emit(state.copyWith(unread: n)));
    });
  }

  final GetInbox _inbox;
  final GetUnreadCount _unread;
  final MarkNotificationsRead _markRead;

  AppNotification _asRead(AppNotification x) => AppNotification(
    id: x.id,
    type: x.type,
    title: x.title,
    body: x.body,
    data: x.data,
    read: true,
    createdAt: x.createdAt,
  );

  /// The first load shows as loading; a refresh keeps the list on screen,
  /// and a failed one leaves it as it was.
  Future<void> _onOpened(
    NotificationsOpened e,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.refreshing) return;
    final first = state.status != NotificationsStatus.ready;
    emit(
      state.copyWith(
        status: first ? NotificationsStatus.loading : null,
        refreshing: true,
      ),
    );
    final res = await _inbox(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(
          status: first ? NotificationsStatus.failure : null,
          failure: () => f,
          noticeTick: first ? null : state.noticeTick + 1,
          refreshing: false,
        ),
      ),
      (inbox) => emit(
        state.copyWith(
          status: NotificationsStatus.ready,
          items: inbox.items,
          unread: inbox.unread,
          failure: () => null,
          refreshing: false,
        ),
      ),
    );
  }
}
