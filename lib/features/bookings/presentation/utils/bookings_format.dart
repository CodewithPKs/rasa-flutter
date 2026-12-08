import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/strings/bookings_strings.dart';

/// '₹1,319' from paise.
String inr(int minor) =>
    '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// 'Tue, 1 Dec · 5:30 PM', or '' when there is no date.
String whenText(DateTime? at) =>
    at == null ? '' : DateFormat('EEE, d MMM · h:mm a').format(at);

/// 'Tuesday, 5:30 PM', beside a date that is already shown.
String dayAndTime(DateTime? at) =>
    at == null ? '' : DateFormat('EEEE, h:mm a').format(at);

/// "Today", "Tomorrow", "In 3 days"; null without a date or once it is over.
String? countdown(DateTime? at, BookingsStrings words, {DateTime? now}) {
  if (at == null) return null;
  final today = now ?? DateTime.now();
  // In UTC every day is 24 hours long.
  final days = DateTime.utc(
    at.year,
    at.month,
    at.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return days < 0 ? null : words.daysAway(days);
}
