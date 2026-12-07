import '../localized_strings.dart';

/// Words on the My bookings screens, in English and Hinglish.
///
/// Statuses, refunds and cancelling are about money, so they are plain in
/// both languages, with no slang. Spa, service and event names, venues and
/// amounts come from the API and are never translated.
class BookingsStrings extends LocalizedStrings {
  const BookingsStrings(super.language);

  String get title => pick(en: 'My bookings', hinglish: 'Meri bookings');

  // The page's tabs.
  String get tabSpa => pick(en: 'Spa', hinglish: 'Spa');
  String get tabEvents => pick(en: 'Events', hinglish: 'Events');
  String get tabStays => pick(en: 'Stays', hinglish: 'Stays');

  /// The bookings didn't load and the failure has no words of its own.
  String get loadFailed => pick(
    en: 'Couldn’t load your bookings',
    hinglish: 'Bookings load nahi ho paayi',
  );

  String get noSpaBookings => pick(
    en: 'No spa bookings yet. Self-care era unlocked? 🧖',
    hinglish: 'Abhi tak koi spa booking nahi. Self-care era unlock karein? 🧖',
  );

  String get noTickets => pick(
    en: 'No tickets yet — find a party in Events 🎉',
    hinglish: 'Abhi tak koi ticket nahi — Events mein party dhoondo 🎉',
  );

  /// The Stays tab's door to My trips.
  String get openMyTrips =>
      pick(en: 'Open My trips', hinglish: 'Mere trips kholo');

  /// A spa booking's or ticket's [status] as the server stores it, in words.
  /// A status the app doesn't know is shown as it is.
  String status(String status) => switch (status) {
    'pending_payment' => pick(
      en: 'Awaiting payment',
      hinglish: 'Payment baaki hai',
    ),
    'confirmed' => pick(en: 'Confirmed', hinglish: 'Confirmed'),
    'in_progress' => pick(en: 'In progress', hinglish: 'Chalu hai'),
    'completed' => pick(en: 'Completed', hinglish: 'Ho gaya'),
    'cancelled' => pick(en: 'Cancelled', hinglish: 'Cancel ho gaya'),
    'no_show' => pick(en: 'Missed', hinglish: 'Miss ho gaya'),
    'refunded' => pick(en: 'Refunded', hinglish: 'Refund ho gaya'),
    'checked_in' => pick(en: 'Checked in', hinglish: 'Check-in ho gaya'),
    _ => status,
  };

  /// After the service name when the therapist comes home.
  String get atHome => pick(en: 'at home', hinglish: 'ghar pe');

  /// [amount] is the refund, e.g. "₹1,319".
  String refunded(String amount) =>
      pick(en: 'refunded $amount', hinglish: '$amount refund ho gaya');

  String ticketCount(int count) =>
      pick(en: '$count × ticket', hinglish: '$count × ticket');

  String ticketCode(String code) =>
      pick(en: 'code $code', hinglish: 'code $code');

  // ── Rating a visit ─────────────────────────────────────────────────────

  String get rateVisit =>
      pick(en: 'Rate your visit ⭐', hinglish: 'Visit ko rate karo ⭐');

  /// The rating sheet's title.
  String howWas(String spaName) =>
      pick(en: 'How was $spaName?', hinglish: '$spaName kaisa laga?');

  String get thanksForRating => pick(
    en: 'Thanks for rating! It helps others pick ⭐',
    hinglish:
        'Rating ke liye thanks! Isse doosron ko chunne mein madad milti hai ⭐',
  );

  String get youRatedThis => pick(
    en: 'You rated this visit ✓',
    hinglish: 'Tumne ye visit rate kar di ✓',
  );

  // ── Cancelling a spa booking ───────────────────────────────────────────

  String get cancelQuestion => pick(
    en: 'Cancel this booking?',
    hinglish: 'Ye booking cancel karni hai?',
  );

  /// The booking was never paid for.
  String get cancelNothingCharged => pick(
    en: 'Nothing was charged yet.',
    hinglish: 'Abhi tak koi paisa nahi kata hai.',
  );

  /// Cancelled before the free-cancellation time.
  String get cancelFullRefund => pick(
    en: 'You get a full refund — you’re cancelling in time.',
    hinglish: 'Poora refund milega — cancel karne ka time abhi baaki hai.',
  );

  /// Cancelled after the free-cancellation time.
  String get cancelNoRefund => pick(
    en: 'It’s close to your slot, so this one isn’t refunded.',
    hinglish: 'Slot ka time paas hai, isliye is booking ka refund nahi milega.',
  );

  String get yesCancel =>
      pick(en: 'Yes, cancel', hinglish: 'Haan, cancel karo');

  /// After cancelling: [refund] is on its way back, e.g. "₹1319".
  String cancelledWithRefund(String refund) => pick(
    en: 'Cancelled. $refund is on its way back.',
    hinglish: 'Cancel ho gaya. $refund wapas aa raha hai.',
  );

  /// After cancelling a booking with nothing to refund.
  String get cancelled => pick(en: 'Cancelled.', hinglish: 'Cancel ho gaya.');
}
