import 'package:intl/intl.dart';

// Formatting with no words in it. Anything with words (nights, "away") is
// in `StayWords` (stay_words.dart), in the language the user picked.

/// ₹ with Indian grouping, no paise: 336000 → "₹3,360".
String inr(int minor) =>
    '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// 'YYYY-MM-DD' for the API, from a local calendar date.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? parseDay(String? s) =>
    s == null || s.isEmpty ? null : DateTime.tryParse('${s}T00:00:00');

/// "Fri, 5 Dec".
String prettyDay(String s) {
  final d = parseDay(s);
  return d == null ? s : DateFormat('EEE, d MMM').format(d);
}

/// Nights from check-in to check-out ('YYYY-MM-DD'); 0 if either is missing.
int nightsBetween(String checkIn, String checkOut) {
  final a = parseDay(checkIn);
  final b = parseDay(checkOut);
  return a == null || b == null ? 0 : b.difference(a).inDays;
}

/// "1.8 km" / "650 m".
String distanceText(int meters) => meters < 1000
    ? '${(meters / 50).round() * 50} m'
    : '${(meters / 1000).toStringAsFixed(meters < 10000 ? 1 : 0)} km';

/// "14:00" → "2 pm", "11:30" → "11:30 am".
String clock12(String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 0;
  final m = parts.length > 1 ? parts[1] : '00';
  final suffix = h >= 12 ? 'pm' : 'am';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return m == '00' ? '$h12 $suffix' : '$h12:$m $suffix';
}
