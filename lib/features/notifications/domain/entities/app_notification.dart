import 'package:equatable/equatable.dart';

/// One row in the bell's inbox.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    this.body = '',
    this.data = const {},
    this.read = false,
    this.createdAt,
  });
  final String id;
  final String type;
  final String title;
  final String body;

  /// Where a tap goes: `screen` (trip, host, chat, verify, booking, event) + `id`.
  final Map<String, String> data;
  final bool read;
  final DateTime? createdAt;

  String get screen => data['screen'] ?? '';
  String get targetId => data['id'] ?? '';

  @override
  List<Object?> get props => [id, type, title, body, data, read, createdAt];
}

class NotificationInbox extends Equatable {
  const NotificationInbox({this.items = const [], this.unread = 0});
  final List<AppNotification> items;
  final int unread;
  @override
  List<Object?> get props => [items, unread];
}
