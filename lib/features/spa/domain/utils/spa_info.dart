import '../entities/spa.dart';

/// Day names indexed like the API's weekday (0 = Sunday).
const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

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

/// Where a spa stands at a given moment.
class OpenStatus {
  const OpenStatus({required this.isOpen, required this.label});

  final bool isOpen;

  /// e.g. 'Open now · till 8:00 PM', 'Closed now · opens tomorrow at 10:00 AM'.
  final String label;
}

/// Today's status from the weekly hours; null when the spa set no hours.
OpenStatus? openStatus(List<SpaHours> week, DateTime now) {
  if (week.isEmpty) return null;
  final today = now.weekday % 7; // DateTime: Monday = 1 … Sunday = 7.
  final mins = now.hour * 60 + now.minute;
  final h = _hoursOn(week, today);
  if (_opens(h)) {
    if (mins >= _minutes(h!.open) && mins < _closeMinutes(h.close)) {
      return OpenStatus(
        isOpen: true,
        label: 'Open now · till ${formatClock(h.close)}',
      );
    }
    if (mins < _minutes(h.open)) {
      return OpenStatus(
        isOpen: false,
        label: 'Opens today at ${formatClock(h.open)}',
      );
    }
  }
  for (var i = 1; i <= 7; i++) {
    final day = (today + i) % 7;
    final next = _hoursOn(week, day);
    if (_opens(next)) {
      final when = i == 1 ? 'tomorrow' : _dayNames[day];
      return OpenStatus(
        isOpen: false,
        label: 'Closed now · opens $when at ${formatClock(next!.open)}',
      );
    }
  }
  return const OpenStatus(isOpen: false, label: 'Closed');
}

/// The week Monday first, for display: ('Mon', '10:00 AM – 8:00 PM') or
/// ('Sun', 'Closed'). The third value marks [today]'s row.
List<(String, String, bool)> weekRows(List<SpaHours> week, DateTime today) {
  const order = [1, 2, 3, 4, 5, 6, 0];
  final now = today.weekday % 7;
  return [
    for (final d in order) (_dayNames[d], _range(_hoursOn(week, d)), d == now),
  ];
}

String _range(SpaHours? h) =>
    _opens(h) ? '${formatClock(h!.open)} – ${formatClock(h.close)}' : 'Closed';

/// 'Every day · 10:00 AM – 8:00 PM' when all seven days match, else null.
String? sameEveryDay(List<SpaHours> week) {
  if (week.isEmpty) return null;
  final hours = [
    for (final d in const [0, 1, 2, 3, 4, 5, 6]) _range(_hoursOn(week, d)),
  ];
  if (hours.first == 'Closed' || hours.any((x) => x != hours.first)) {
    return null;
  }
  return 'Every day · ${hours.first}';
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
