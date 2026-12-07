import '../localized_strings.dart';

/// Words on the events screens: list, detail, tickets, Nearby and hosting,
/// in English and Hinglish.
///
/// Ticket and pass payments, ages and the Nearby privacy rules are plain in
/// both languages, with no slang. Event names, venues, cities, house rules
/// and prices come from the API and are never translated.
class EventsStrings extends LocalizedStrings {
  const EventsStrings(super.language);

  // ── Events list ────────────────────────────────────────────────────────

  String get title => pick(en: 'Party scene 🎉', hinglish: 'Party scene 🎉');

  String get intro => pick(
    en:
        'Meetups and parties at licensed venues. Photo ID is checked at the '
        'door — safe vibes only 🛡️',
    hinglish:
        'Licensed venues pe meetups aur parties. Entry pe photo ID check hota '
        'hai — safe vibes only 🛡️',
  );

  String get hostYourOwn =>
      pick(en: 'Host your own event 🎤', hinglish: 'Apna event host kar 🎤');

  String get hostForNine => pick(
    en: 'Become an organiser for just ₹9 — anyone can host',
    hinglish: 'Sirf ₹9 mein organiser ban — koi bhi host kar sakta hai',
  );

  /// The city chip that shows events in every city.
  String get allCities => pick(en: 'All', hinglish: 'Sab');

  /// The events list (or Home's party rail) didn't load.
  String get listLoadFailed =>
      pick(en: 'Couldn’t load events 😵', hinglish: 'Events load nahi hue 😵');

  String get noneAnywhere => pick(
    en: 'No events yet 😴 — be the first to host one!',
    hinglish: 'Abhi koi event nahi 😴 — pehla tu hi host kar de!',
  );

  String noneIn(String city) => pick(
    en: 'No events in $city yet 😴 — be the first to host one!',
    hinglish: '$city mein abhi koi event nahi 😴 — pehla tu hi host kar de!',
  );

  /// How many tickets are sold.
  String going(int count) =>
      pick(en: '$count going', hinglish: '$count ja rahe hain');

  /// The Nearby feature's name, the same in both languages.
  String get nearby => pick(en: 'Nearby', hinglish: 'Nearby');

  // ── Event card ─────────────────────────────────────────────────────────

  String get free => pick(en: 'Free', hinglish: 'Free');

  String spotsLeft(int count) => pick(
    en: '🔥 Only $count spot${count == 1 ? '' : 's'} left',
    hinglish: '🔥 Sirf $count spots bache',
  );

  // ── Event page ─────────────────────────────────────────────────────────

  String get detailLoadFailed => pick(
    en: 'Couldn’t load this event.',
    hinglish: 'Ye event load nahi ho paaya.',
  );

  String ageRange(int min, int max) => pick(
    en: 'Age $min–$max · balanced guest list',
    hinglish: 'Umar $min–$max · balanced guest list',
  );

  String get photoIdAtDoor =>
      pick(en: 'Photo ID at the door', hinglish: 'Entry pe photo ID');

  String get nameMustMatch => pick(
    en: 'Name on the ticket must match',
    hinglish: 'Ticket aur ID pe naam same hona chahiye',
  );

  String get nearbyWorksHere =>
      pick(en: 'Nearby works here', hinglish: 'Yahan Nearby chalta hai');

  String get nearbyWorksHereHint => pick(
    en: 'See others who turned it on',
    hinglish: 'Jinhone ise on kiya hai, unhe dekho',
  );

  /// Section title (shown in capitals).
  String get houseRules => pick(en: 'House rules', hinglish: 'House rules');

  String ticketCount(int count) => pick(
    en: '$count ticket${count == 1 ? '' : 's'}',
    hinglish: '$count ticket',
  );

  String get book => pick(en: 'Book', hinglish: 'Book karo');

  String get ticketBooked => pick(
    en: 'Ticket booked! QR sent by SMS.',
    hinglish: 'Ticket book ho gaya! QR SMS pe bhej diya hai.',
  );

  /// What the payment sheet says a ticket payment is for.
  String ticketPaymentDescription(String ticketCode) => pick(
    en: 'Rasa event ticket $ticketCode',
    hinglish: 'Rasa event ticket $ticketCode',
  );

  // ── Organiser pass (₹9 for 30 days) ────────────────────────────────────

  String get organiseTitle =>
      pick(en: 'Organise an event', hinglish: 'Event organise karo');

  String get passTitle => pick(
    en: 'Host your own event for ₹9',
    hinglish: 'Sirf ₹9 mein apna event host karo',
  );

  String get passBody => pick(
    en:
        'The ₹9 organiser pass is valid for 30 days. Create and publish '
        'events, set your own ticket price, and sell tickets to the Rasa '
        'community.',
    hinglish:
        '₹9 ka organiser pass 30 din tak chalta hai. Events banao aur publish '
        'karo, ticket ki price khud set karo, aur Rasa community ko tickets '
        'becho.',
  );

  /// What the pass gives.
  List<String> get passPerks => [
    pick(
      en: 'Create unlimited events',
      hinglish: 'Jitne chaho utne events banao',
    ),
    pick(
      en: 'Set your own ticket price',
      hinglish: 'Ticket ki price khud set karo',
    ),
    pick(
      en: 'Show up in Events for everyone',
      hinglish: 'Tumhare events sabko Events mein dikhenge',
    ),
    pick(
      en: 'ID checks + house rules built in',
      hinglish: 'ID check aur house rules pehle se shaamil',
    ),
  ];

  String get becomeOrganiser =>
      pick(en: 'Become an organiser · ₹9', hinglish: 'Organiser bano · ₹9');

  /// What the payment sheet says the pass payment is for.
  String get organiserPassPaymentDescription => pick(
    en: 'Rasa event organiser pass',
    hinglish: 'Rasa event organiser pass',
  );

  /// The pass is paid for and active.
  String get passActive => pick(
    en: 'You can now organise events!',
    hinglish: 'Pass active ho gaya — ab events organise karo!',
  );

  // ── New event form ─────────────────────────────────────────────────────

  // Field labels (shown in capitals).
  String get eventTitle => pick(en: 'Event title', hinglish: 'Event ka naam');
  String get venue => pick(en: 'Venue', hinglish: 'Venue');
  String get city => pick(en: 'City', hinglish: 'Shehar');
  String get when => pick(en: 'When', hinglish: 'Kab');
  String get ticketPrice =>
      pick(en: 'Ticket price (₹)', hinglish: 'Ticket price (₹)');
  String get capacity => pick(en: 'Capacity', hinglish: 'Capacity');

  String get eventTitleHint =>
      pick(en: 'e.g. Rooftop Open Mic', hinglish: 'jaise Rooftop Open Mic');
  String get venueHint =>
      pick(en: 'e.g. Rajwada Rooftop', hinglish: 'jaise Rajwada Rooftop');

  String get pickDateTime =>
      pick(en: 'Pick date & time', hinglish: 'Date aur time chuno');

  String get fillEverything => pick(
    en: 'Fill in the title, venue, date, price and capacity',
    hinglish: 'Title, venue, date, price aur capacity bharo',
  );

  String get publish =>
      pick(en: 'Publish event', hinglish: 'Event publish karo');

  String get published =>
      pick(en: 'Event published! 🎉', hinglish: 'Event publish ho gaya! 🎉');

  // ── Nearby (plain: it is about where people are) ───────────────────────

  String get youAreVisible =>
      pick(en: 'You are visible here', hinglish: 'Tum yahan visible ho');

  String get youAreHidden =>
      pick(en: 'You are hidden', hinglish: 'Tum hidden ho');

  String get turnsOffIn3Hours => pick(
    en: 'Turns off by itself in 3 hours',
    hinglish: '3 ghante mein apne aap band ho jaayega',
  );

  String get onlyMutualSee => pick(
    en: 'Only people who also turn this on can see you',
    hinglish: 'Sirf wahi log tumhe dekh sakte hain jo ise on karte hain',
  );

  String get nobodyVisible => pick(
    en: 'No one else is visible here yet. Check back during the event.',
    hinglish:
        'Abhi yahan koi aur visible nahi hai. Event ke time dobara dekhna.',
  );

  /// A nearby person's rounded distance.
  String metresAway(int metres) =>
      pick(en: 'About $metres m away', hinglish: 'Lagbhag $metres m door');

  String get distancesRounded => pick(
    en: 'Distances are rounded. Your exact location is never shown.',
    hinglish:
        'Distance round karke dikhaya jaata hai. Tumhari exact location kabhi '
        'nahi dikhti.',
  );

  /// How Nearby works, shown while it is off.
  List<String> get nearbyRules => [
    pick(
      en: 'Off by default, and only at events you have a ticket for.',
      hinglish:
          'Shuru mein band rehta hai, aur sirf un events pe chalta hai jinka '
          'ticket tumhare paas hai.',
    ),
    pick(
      en:
          'You only see people who also turned it on. They only see you while '
          'it is on.',
      hinglish:
          'Tumhe sirf wahi log dikhenge jinhone ise on kiya hai. Wo tumhe tabhi '
          'dekh sakte hain jab ye on ho.',
    ),
    pick(
      en: 'Distance is rounded. Exact location is never shown.',
      hinglish:
          'Distance round karke dikhaya jaata hai. Exact location kabhi nahi '
          'dikhti.',
    ),
    pick(
      en: 'Switches off after 3 hours, or when you leave the venue.',
      hinglish:
          '3 ghante baad, ya venue se nikalte hi, apne aap band ho jaata hai.',
    ),
  ];

  /// A nearby person whose name the server didn't send.
  String get someone => pick(en: 'Someone', hinglish: 'Koi');
}
