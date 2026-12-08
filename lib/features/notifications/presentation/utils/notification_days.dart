import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/strings/notifications_strings.dart';

import '../../domain/entities/app_notification.dart';

/// Notifications of one day, in the order they came. [day] is null for those
/// without a date.
typedef NotificationDay = ({DateTime? day, List<AppNotification> items});

/// [items] split wherever the (local) day changes.
List<NotificationDay> notificationDays(List<AppNotification> items) {
  final days = <NotificationDay>[];
  for (final n in items) {
    final at = n.createdAt?.toLocal();
    final day = at == null ? null : DateTime(at.year, at.month, at.day);
    if (days.isEmpty || days.last.day != day) {
      days.add((day: day, items: [n]));
    } else {
      days.last.items.add(n);
    }
  }
  return days;
}

/// "Today", "Yesterday", else "Monday, 3 March" (with the year when it isn't
/// this one).
String notificationDayTitle(
  DateTime day,
  NotificationsStrings words, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  if (day == DateTime(today.year, today.month, today.day)) return words.today;
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return words.yesterday;
  }
  return DateFormat(
    day.year == today.year ? 'EEEE, d MMMM' : 'd MMMM y',
  ).format(day);
}
