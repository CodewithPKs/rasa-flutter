import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/push_message.dart';

/// Notifications on the phone itself, while the app is closed or open.
abstract interface class PushRepository {
  /// Asks the user if needed and registers this phone with the server. False
  /// when push is not set up or the user said no.
  Future<Either<Failure, bool>> enable();

  /// Messages that arrive while the app is open, and ones the user tapped
  /// (also the one that started the app).
  Stream<PushMessage> get messages;

  /// This phone stops getting the last person's notifications.
  Future<void> disable();
}
