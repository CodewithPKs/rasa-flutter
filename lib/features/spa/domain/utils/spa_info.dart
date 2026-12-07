import 'package:equatable/equatable.dart';

import '../entities/spa.dart';

/// '13:30' → '1:30 PM'.
String formatClock(String hhmm) {
  final p = hhmm.split(':');
  var h = int.tryParse(p[0]) ?? 0;
  final m = p.length > 1 ? p[1].padLeft(2, '0') : '00';
  final ap = h >= 12 ? 'PM' : 'AM';
  h = h % 12 == 0 ? 12 : h % 12;
  return '$h:$m $ap';
}

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return (int.tryParse(p[0]) ?? 0) * 60 +
      (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
}

/// Closing at '00:00' means midnight, the end of the day.
int _closeMinutes(String hhmm) {
  final m = _minutes(hhmm);
  return m == 0 ? 24 * 60 : m;
}

SpaHours? _hoursOn(List<SpaHours> week, int weekday) {
  for (final h in week) {
    if (h.weekday == weekday) return h;
  }
  return null;
}

bool _opens(SpaHours? h) =>
    h != null && !h.closed && _closeMinutes(h.close) > _minutes(h.open);

/// The hours a spa is open on a day, 24-hour 'HH:mm'.
typedef OpenHours = ({String open, String close});

/// The day's hours, or null when the spa doesn't open that day.
OpenHours? _openHours(SpaHours? h) =>
    _opens(h) ? (open: h!.open, close: h.close) : null;

bool _sameHours(OpenHours a, OpenHours b) =>
    _minutes(a.open) == _minutes(b.open) &&
    _closeMinutes(a.close) == _closeMinutes(b.close);

/// Where a spa stands at a given moment. The page puts it into words.
enum OpenState {
  /// Open now, until [OpenStatus.time].
  open,

  /// Not open yet today; opens at [OpenStatus.time].
  opensToday,

  /// Closed now; opens tomorrow at [OpenStatus.time].
  opensTomorrow,

  /// Closed now; opens on [OpenStatus.weekday] at [OpenStatus.time].
  opensLater,

  /// Closed every day of the week.
  closed,
}

/// Today's opening status, e.g. open till 20:00, or closed and opening
/// tomorrow at 10:00.
class OpenStatus extends Equatable {
  const OpenStatus(this.state, {this.time, this.weekday});

  final OpenState state;

  /// 24-hour 'HH:mm': the closing time while open, otherwise the next
  /// opening time. Null when [state] is [OpenState.closed].
  final String? time;

  /// The day it next opens (the API's weekday, 0 = Sunday), for
  /// [OpenState.opensLater].
  final int? weekday;

  bool get isOpen => state == OpenState.open;

  @override
  List<Object?> get props => [state, time, weekday];
}

/// Today's status from the weekly hours; null when the spa set no hours.
OpenStatus? openStatus(List<SpaHours> week, DateTime now) {
  if (week.isEmpty) return null;
  final today = now.weekday % 7; // DateTime: Monday = 1 … Sunday = 7.
  final mins = now.hour * 60 + now.minute;
  final h = _hoursOn(week, today);
  if (_opens(h)) {
    if (mins >= _minutes(h!.open) && mins < _closeMinutes(h.close)) {
      return OpenStatus(OpenState.open, time: h.close);
    }
    if (mins < _minutes(h.open)) {
      return OpenStatus(OpenState.opensToday, time: h.open);
    }
  }
  for (var i = 1; i <= 7; i++) {
    final day = (today + i) % 7;
    final next = _hoursOn(week, day);
    if (_opens(next)) {
      return i == 1
          ? OpenStatus(OpenState.opensTomorrow, time: next!.open)
          : OpenStatus(OpenState.opensLater, time: next!.open, weekday: day);
    }
  }
  return const OpenStatus(OpenState.closed);
}

/// One day of the week, for display: the API's weekday (0 = Sunday), its
/// hours (null when closed) and whether it is today.
typedef WeekRow = ({int weekday, OpenHours? hours, bool isToday});

/// The week Monday first; [today]'s row is marked.
List<WeekRow> weekRows(List<SpaHours> week, DateTime today) {
  const order = [1, 2, 3, 4, 5, 6, 0];
  final now = today.weekday % 7;
  return [
    for (final d in order)
      (weekday: d, hours: _openHours(_hoursOn(week, d)), isToday: d == now),
  ];
}

/// The hours when all seven days are the same (e.g. 10:00–20:00 every day),
/// else null.
OpenHours? sameEveryDay(List<SpaHours> week) {
  if (week.isEmpty) return null;
  final hours = [
    for (final d in const [0, 1, 2, 3, 4, 5, 6]) _openHours(_hoursOn(week, d)),
  ];
  final first = hours.first;
  if (first == null || hours.any((x) => x == null || !_sameHours(x, first))) {
    return null;
  }
  return first;
}

/// The address as one line, without repeating the area or city when the
/// owner already typed them into the address.
String fullAddress(Spa spa) {
  final line = spa.addressLine.trim();
  final parts = <String>[if (line.isNotEmpty) line];
  for (final extra in [spa.area.trim(), spa.city.trim()]) {
    if (extra.isEmpty) continue;
    final seen = parts.any(
      (p) => p.toLowerCase().contains(extra.toLowerCase()),
    );
    if (!seen) parts.add(extra);
  }
  return parts.join(', ');
}
