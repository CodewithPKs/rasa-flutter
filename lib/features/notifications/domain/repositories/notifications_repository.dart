import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, NotificationInbox>> inbox();
  Future<Either<Failure, int>> unreadCount();

  /// Marks one (or, with null, every) notification read; returns unread left.
  Future<Either<Failure, int>> markRead(String? id);
}
