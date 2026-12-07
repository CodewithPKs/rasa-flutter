import '../localized_strings.dart';

/// Words on the spa screens: list, detail, slots and booking, in English and
/// Hinglish.
///
/// Prices, GST, the payment button and the booking's confirmation are plain
/// in both languages, with no slang. Spa, service and therapist names, prices
/// and addresses come from the API and are never translated.
class SpaStrings extends LocalizedStrings {
  const SpaStrings(super.language);

  // ── Spa list ───────────────────────────────────────────────────────────

  String get listTitle => pick(en: 'Spa time 🌿', hinglish: 'Spa time 🌿');

  String get searchHint => pick(
    en: 'Massage, facial, hair spa…',
    hinglish: 'Massage, facial, hair spa…',
  );

  // The list's filter chips ("Home visit" is [homeVisit]).
  String get filterAll => pick(en: 'All', hinglish: 'Sab');
  String get filterMassage => pick(en: 'Massage', hinglish: 'Massage');
  String get filterFacial => pick(en: 'Facial', hinglish: 'Facial');
  String get filterCouple => pick(en: 'Couple', hinglish: 'Couple');
  String get filterUnder1000 =>
      pick(en: 'Under ₹1,000', hinglish: '₹1,000 se kam');

  /// The spa list (or Home's spa rail) didn't load.
  String get listLoadFailed =>
      pick(en: 'Couldn’t load spas 😵', hinglish: 'Spas load nahi hue 😵');

  String get emptyFilter => pick(
    en: 'Nothing here with this filter yet 🙈 — try another one',
    hinglish: 'Is filter mein abhi kuch nahi 🙈 — doosra try kar',
  );

  // ── Spa cards and badges ───────────────────────────────────────────────

  /// In place of the score while a spa has no ratings yet.
  String get ratingNew => pick(en: 'New', hinglish: 'Naya');

  String reviewCount(int count) => pick(
    en: '$count review${count == 1 ? '' : 's'}',
    hinglish: '$count reviews',
  );

  /// A person at Rasa checked the licence document.
  String get licensed => pick(en: 'Licensed ✓', hinglish: 'Licensed ✓');

  /// A filter chip, a card badge and a line of the price.
  String get homeVisit => pick(en: 'Home visit', hinglish: 'Home visit');

  // ── Spa page ───────────────────────────────────────────────────────────

  String get detailLoadFailed => pick(
    en: 'Couldn’t load this spa.',
    hinglish: 'Ye spa load nahi ho paaya.',
  );

  String tradeLicence(String number) =>
      pick(en: 'Trade licence $number', hinglish: 'Trade licence $number');

  // Section titles (shown in capitals).
  String get about => pick(en: 'About', hinglish: 'Spa ke baare mein');
  String get whenAndWhere =>
      pick(en: 'When & where 📍', hinglish: 'Kab aur kahan 📍');
  String get whatYouGet =>
      pick(en: 'What you get here ✨', hinglish: 'Yahan kya milega ✨');
  String get meetTheTeam => pick(en: 'Meet the team', hinglish: 'Team se milo');
  String get reviews => pick(en: 'Reviews ⭐', hinglish: 'Reviews ⭐');
  String get service => pick(en: 'Service', hinglish: 'Service');
  String get where => pick(en: 'Where', hinglish: 'Kahan');
  String get therapistPreference =>
      pick(en: 'Therapist preference', hinglish: 'Therapist preference');
  String get day => pick(en: 'Day', hinglish: 'Din');
  String get time => pick(en: 'Time', hinglish: 'Time');

  // What the spa offers.
  String get licenceChecked => pick(
    en: 'Licence checked by Rasa ✓',
    hinglish: 'Licence Rasa ne check kiya ✓',
  );
  String get homeVisits => pick(en: 'Home visits', hinglish: 'Home visits');
  String get coupleRoom => pick(en: 'Couple room', hinglish: 'Couple room');

  // The team, and the therapist the customer prefers.
  String get female => pick(en: 'Female', hinglish: 'Female');
  String get male => pick(en: 'Male', hinglish: 'Male');
  String get anyTherapist => pick(en: 'Any', hinglish: 'Koi bhi');

  String yearsExperience(int years) =>
      pick(en: '$years yrs exp', hinglish: '$years saal exp');

  // ── Booking ────────────────────────────────────────────────────────────

  String minutes(int count) => pick(en: '$count min', hinglish: '$count min');

  String get atTheSpa => pick(en: 'At the spa', hinglish: 'Spa pe');
  String get atMyHome => pick(en: 'At my home', hinglish: 'Mere ghar pe');

  /// Under "At my home" when the spa visits homes: the visit costs extra.
  String get homeVisitNote => pick(
    en: '+ fee · verified therapist',
    hinglish: '+ fee · verified therapist',
  );

  String get homeVisitNotOffered =>
      pick(en: 'Not offered here', hinglish: 'Yahan available nahi');

  /// The first of the days to pick from.
  String get today => pick(en: 'Today', hinglish: 'Aaj');

  String get noSlots => pick(
    en: 'Closed or no slots this day — try another day.',
    hinglish: 'Is din spa band hai ya slot nahi hai — doosra din try karo.',
  );

  // The price card: plain, the amounts come from the quote.
  String get plusDiscount => pick(en: 'Plus 10% off', hinglish: 'Plus 10% off');
  String gst(int percent) =>
      pick(en: 'GST $percent%', hinglish: 'GST $percent%');
  String get total => pick(en: 'Total', hinglish: 'Total');

  /// Kept short: it shares the bottom bar with the total.
  String get bookAndPay => pick(en: 'Book & pay', hinglish: 'Book & pay karo');

  /// What the payment sheet says this payment is for.
  String paymentDescription(String bookingCode) => pick(
    en: 'Rasa spa booking $bookingCode',
    hinglish: 'Rasa spa booking $bookingCode',
  );

  // ── Booking confirmed ──────────────────────────────────────────────────

  String get bookingConfirmed =>
      pick(en: 'Booking confirmed', hinglish: 'Booking confirm ho gayi');

  String get detailsSent => pick(
    en: 'We’ve sent the details by SMS and WhatsApp.',
    hinglish: 'Details SMS aur WhatsApp pe bhej di hain.',
  );

  String get bookingId => pick(en: 'Booking ID', hinglish: 'Booking ID');
  String get spa => pick(en: 'Spa', hinglish: 'Spa');
  String get when => pick(en: 'When', hinglish: 'Kab');

  /// Where a home visit happens.
  String get yourHome => pick(en: 'Your home', hinglish: 'Tumhara ghar');

  /// The amount paid for the booking.
  String get paid => pick(en: 'Paid', hinglish: 'Pay kiya');

  String get backToHome =>
      pick(en: 'Back to home', hinglish: 'Home pe wapas chalo');

  // ── Opening hours and address ──────────────────────────────────────────

  String openUntil(String time) =>
      pick(en: 'Open now · till $time', hinglish: 'Abhi khula hai · $time tak');

  String opensToday(String time) =>
      pick(en: 'Opens today at $time', hinglish: 'Aaj $time pe khulega');

  String opensTomorrow(String time) => pick(
    en: 'Closed now · opens tomorrow at $time',
    hinglish: 'Abhi band hai · kal $time pe khulega',
  );

  /// [day] is the short weekday name, e.g. "Mon".
  String opensOn(String day, String time) => pick(
    en: 'Closed now · opens $day at $time',
    hinglish: 'Abhi band hai · $day ko $time pe khulega',
  );

  /// A day the spa doesn't open, or a spa closed all week.
  String get closed => pick(en: 'Closed', hinglish: 'Band');

  /// [hours] is e.g. "10:00 AM – 8:00 PM".
  String everyDay(String hours) =>
      pick(en: 'Every day · $hours', hinglish: 'Roz · $hours');

  String get tapForAllDays => pick(
    en: 'Tap for all days',
    hinglish: 'Saare din dekhne ke liye tap karo',
  );

  String get copyAddress =>
      pick(en: 'Copy address', hinglish: 'Address copy karo');

  String get addressCopied =>
      pick(en: 'Address copied 📋', hinglish: 'Address copy ho gaya 📋');
}
