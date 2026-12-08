import 'package:intl/intl.dart';
import 'package:rasa/core/l10n/strings/events_strings.dart';

import '../../domain/entities/event_entities.dart';

/// "₹1,299", or "Free" for nothing.
String eventPrice(EventsStrings words, int minor) => minor == 0
    ? words.free
    : '₹${NumberFormat.decimalPattern('en_IN').format((minor / 100).round())}';

/// Fills the skeletons while an event loads; its words are never readable.
final Event eventPlaceholder = Event(
  id: '',
  title: 'An evening somewhere',
  description: '',
  city: 'Your city',
  venue: 'The venue',
  lng: 0,
  lat: 0,
  startAt: DateTime(2030, 1, 10, 19),
  priceMinor: 29900,
  capacity: 100,
  ticketsSold: 20,
  photos: const [],
  houseRules: const [],
  minAge: 18,
  maxAge: 60,
  nearbyEnabled: false,
);
