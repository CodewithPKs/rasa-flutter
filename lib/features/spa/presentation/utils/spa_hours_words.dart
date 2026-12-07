import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';

import '../../domain/utils/spa_info.dart';

/// 'Mon' … 'Sun' for the API's weekday (0 = Sunday). 1 Jan 2023 was a
/// Sunday, so day 1 + weekday falls on that weekday.
String apiWeekdayShort(int weekday) =>
    DateFormat.E().format(DateTime(2023, 1, 1 + weekday));

/// '10:00 AM – 8:00 PM', or "Closed" when [hours] is null.
String hoursText(OpenHours? hours, SpaStrings words) => hours == null
    ? words.closed
    : '${formatClock(hours.open)} – ${formatClock(hours.close)}';

/// Today's [status] in words, e.g. "Open now · till 8:00 PM".
String openStatusText(OpenStatus status, SpaStrings words) {
  final time = formatClock(status.time ?? '');
  return switch (status.state) {
    OpenState.open => words.openUntil(time),
    OpenState.opensToday => words.opensToday(time),
    OpenState.opensTomorrow => words.opensTomorrow(time),
    OpenState.opensLater => words.opensOn(
      apiWeekdayShort(status.weekday ?? 0),
      time,
    ),
    OpenState.closed => words.closed,
  };
}
