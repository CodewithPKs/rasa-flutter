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

  String get listTitle => pick(en: 'Spa time', hinglish: 'Spa time');

  String get searchHint => pick(
    en: 'Massage, facial, hair spa…',
    hinglish: 'Massage, facial, hair spa…',
  );

  // The list's filter chips ("Home visit" is [homeVisit]).
  String get filterAll => pick(en: 'All', hinglish: 'Sab');
  String get filterCouple => pick(en: 'Couple', hinglish: 'Couple');

  // The order of the list.
  String get sortTitle =>
      pick(en: 'Sort by', hinglish: 'Kis hisaab se dekhein');
  String get sortNearest => pick(en: 'Nearest', hinglish: 'Sabse paas');

  /// In place of "Nearest" while no distance is known.
  String get sortSuggested => pick(en: 'Suggested', hinglish: 'Suggested');
  String get sortTopRated => pick(en: 'Top rated', hinglish: 'Top rated');

  /// The spa list (or Home's spa rail) didn't load.
  String get listLoadFailed =>
      pick(en: 'Couldn’t load spas', hinglish: 'Spas load nahi hue');

  // Nothing to list: the city has no spas, or the search or filter hides
  // them all.
  String get emptyTitle =>
      pick(en: 'No spas here yet', hinglish: 'Yahan abhi koi spa nahi');
  String get emptyCity => pick(
    en: 'No spa is listed in this city yet. Look around another one?',
    hinglish:
        'Is sheher mein abhi koi spa list nahi hai. Doosra sheher dekhein?',
  );
  String get emptyFilterTitle =>
      pick(en: 'Nothing matches', hinglish: 'Kuch match nahi hua');
  String get emptyFilter => pick(
    en: 'Try another filter or a shorter search.',
    hinglish: 'Doosra filter try karo, ya chhota search.',
  );
  String get showAll =>
      pick(en: 'Show all spas', hinglish: 'Saare spas dikhao');

  // ── Spa cards and badges ───────────────────────────────────────────────

  /// In place of the score while a spa has no ratings yet.
  String get ratingNew => pick(en: 'New', hinglish: 'Naya');

  String reviewCount(int count) => pick(
    en: '$count review${count == 1 ? '' : 's'}',
    hinglish: '$count reviews',
  );

  /// A person at Relaxxify checked the licence document.
  String get licensed =>
      pick(en: 'Licence checked', hinglish: 'Licence checked');

  /// A filter chip, a card badge and a line of the price.
  String get homeVisit => pick(en: 'Home visit', hinglish: 'Home visit');

  // ── Spa page ───────────────────────────────────────────────────────────

  String get detailLoadFailed => pick(
    en: 'Couldn’t load this spa.',
    hinglish: 'Ye spa load nahi ho paaya.',
  );

  String tradeLicence(String number) =>
      pick(en: 'Trade licence $number', hinglish: 'Trade licence $number');

  // Section titles.
  String get about => pick(en: 'About', hinglish: 'Spa ke baare mein');
  String get whenAndWhere =>
      pick(en: 'When & where', hinglish: 'Kab aur kahan');
  String get whatYouGet =>
      pick(en: 'What you get here', hinglish: 'Yahan kya milega');
  String get meetTheTeam => pick(en: 'Meet the team', hinglish: 'Team se milo');
  String get reviews => pick(en: 'Reviews', hinglish: 'Reviews');
  String get services => pick(en: 'Services', hinglish: 'Services');
  String get noServices => pick(
    en: 'This spa hasn’t listed its services yet.',
    hinglish: 'Is spa ne abhi services list nahi ki hain.',
  );
  String get service => pick(en: 'Service', hinglish: 'Service');
  String get where => pick(en: 'Where', hinglish: 'Kahan');
  String get therapistPreference =>
      pick(en: 'Therapist preference', hinglish: 'Therapist preference');
  String get day => pick(en: 'Day', hinglish: 'Din');
  String get time => pick(en: 'Time', hinglish: 'Time');

  // What the spa offers.
  String get licenceChecked => pick(
    en: 'Licence checked by Relaxxify',
    hinglish: 'Licence Relaxxify ne check kiya',
  );
  String get homeVisits => pick(en: 'Home visits', hinglish: 'Home visits');
  String get coupleRoom => pick(en: 'Couple room', hinglish: 'Couple room');

  // The team, and the therapist the customer prefers.
  String get female => pick(en: 'Female', hinglish: 'Female');
  String get male => pick(en: 'Male', hinglish: 'Male');
  String get anyTherapist => pick(en: 'Any', hinglish: 'Koi bhi');

  String yearsShort(int years) =>
      pick(en: '$years yrs', hinglish: '$years saal');
  String get experience => pick(en: 'Experience', hinglish: 'Experience');
  String get skills => pick(en: 'Skills', hinglish: 'Skills');
  String get languages => pick(en: 'Languages', hinglish: 'Bhashayein');
  String speaks(String languages) =>
      pick(en: 'Speaks $languages', hinglish: '$languages bolte hain');
  String yearsExperience(int years) =>
      pick(en: '$years yrs exp', hinglish: '$years saal exp');

  String get share => pick(en: 'Share', hinglish: 'Share karo');

  /// What the share sheet sends about a spa; [place] is its area and city.
  String shareSpa(String name, String place) => pick(
    en: 'Found this spa on Relaxxify: $name, $place',
    hinglish: 'Relaxxify pe ye spa mila: $name, $place',
  );

  String get book => pick(en: 'Book', hinglish: 'Book karo');

  /// Under the price in the bottom bar: [service] and its GST.
  String withGst(String service) =>
      pick(en: 'With GST · $service', hinglish: 'GST ke saath · $service');

  /// Under the price while only the price before GST is known.
  String beforeGst(String service) =>
      pick(en: 'Before GST · $service', hinglish: 'GST se pehle · $service');

  // ── Booking ────────────────────────────────────────────────────────────

  String step(int number, int of) =>
      pick(en: 'Step $number of $of', hinglish: 'Step $number / $of');

  // The question each step asks.
  String get askService =>
      pick(en: 'What would you like?', hinglish: 'Kya karwana hai?');
  String get askPlace =>
      pick(en: 'Where, and with whom?', hinglish: 'Kahan, aur kiske saath?');
  String get askTime =>
      pick(en: 'When suits you?', hinglish: 'Kab theek rahega?');
  String get askReview =>
      pick(en: 'Check and pay', hinglish: 'Check karo aur pay karo');
  String get next => pick(en: 'Continue', hinglish: 'Aage badho');

  // Parts of the day over the free times.
  String get morning => pick(en: 'Morning', hinglish: 'Subah');
  String get afternoon => pick(en: 'Afternoon', hinglish: 'Dopahar');
  String get evening => pick(en: 'Evening', hinglish: 'Shaam');

  String get therapist => pick(en: 'Therapist', hinglish: 'Therapist');
  String get priceDetails =>
      pick(en: 'Price details', hinglish: 'Price ki details');
  String get coinsUsed => pick(en: 'Coins used', hinglish: 'Coins use hue');
  String get quoteFailed => pick(
    en: 'Couldn’t load the price. You can pay once it shows.',
    hinglish: 'Price load nahi hua. Price dikhne ke baad pay kar sakte ho.',
  );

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
    en: 'Relaxxify spa booking $bookingCode',
    hinglish: 'Relaxxify spa booking $bookingCode',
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
  String get homeAddress =>
      pick(en: 'Your address', hinglish: 'Tumhara address');

  String get homeAddressHint => pick(
    en: 'House number, street, area, landmark',
    hinglish: 'Ghar number, gali, area, landmark',
  );

  String get yourHome => pick(en: 'Your home', hinglish: 'Tumhara ghar');

  /// The amount paid for the booking.
  String get paid => pick(en: 'Paid', hinglish: 'Pay kiya');

  /// What the share sheet sends about a booking.
  String shareBooking({
    required String spa,
    required String service,
    required String when,
    required String where,
  }) => pick(
    en: 'My spa booking on Relaxxify: $service at $spa. $when, $where.',
    hinglish:
        'Relaxxify pe meri spa booking: $spa mein $service. $when, $where.',
  );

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
      pick(en: 'Address copied', hinglish: 'Address copy ho gaya');

  String get directions => pick(en: 'Directions', hinglish: 'Rasta dekho');
  String get mapsFailed => pick(
    en: 'Couldn’t open maps. Copy the address instead.',
    hinglish: 'Maps nahi khul paaya. Address copy kar lo.',
  );
}
