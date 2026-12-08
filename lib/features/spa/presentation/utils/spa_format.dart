import 'package:intl/intl.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';

import '../../domain/entities/spa.dart';

/// '₹1,499' from paise.
String inr(int minor) =>
    '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// 'Tue 1 Dec'.
String dayLabel(DateTime d) => DateFormat('EEE d MMM').format(d);

/// '1 Dec', where space is short.
String shortDay(DateTime d) => DateFormat('d MMM').format(d);

/// 'Arera Colony, Bhopal'.
String spaPlace(Spa spa) =>
    [spa.area, spa.city].where((s) => s.trim().isNotEmpty).join(', ');

/// What the heart keeps of [spa].
SavedPlace savedSpa(Spa spa) => SavedPlace(
  kind: PlaceKind.spa,
  id: spa.id,
  title: spa.name,
  place: spaPlace(spa),
  photo: spa.firstPhoto ?? '',
);
