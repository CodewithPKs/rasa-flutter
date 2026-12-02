import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

class GetInbox implements UseCase<NotificationInbox, NoParams> {
  const GetInbox(this._r);
  final NotificationsRepository _r;
  @override
  Future<Either<Failure, NotificationInbox>> call(NoParams _) => _r.inbox();
}

class GetUnreadCount implements UseCase<int, NoParams> {
  const GetUnreadCount(this._r);
  final NotificationsRepository _r;
  @override
  Future<Either<Failure, int>> call(NoParams _) => _r.unreadCount();
}

/// Pass null to mark everything read.
class MarkNotificationsRead implements UseCase<int, String?> {
  const MarkNotificationsRead(this._r);
  final NotificationsRepository _r;
  @override
  Future<Either<Failure, int>> call(String? id) => _r.markRead(id);
}
