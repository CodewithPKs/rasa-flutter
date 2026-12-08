import 'package:equatable/equatable.dart';

import 'app_notification.dart';

class PushMessage extends Equatable {
  const PushMessage(this.notification, {required this.tapped});

  final AppNotification notification;

  /// The user tapped it; otherwise it arrived while the app was open.
  final bool tapped;

  @override
  List<Object?> get props => [notification, tapped];
}
