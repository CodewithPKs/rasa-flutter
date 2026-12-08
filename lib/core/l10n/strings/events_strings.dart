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

  String get title => pick(en: 'Party scene', hinglish: 'Party scene');

  String get intro => pick(
    en:
        'Meetups and parties at licensed venues. Photo ID is checked at the '
        'door.',
    hinglish:
        'Licensed venues pe meetups aur parties. Entry pe photo ID check hota '
        'hai.',
  );

  String get hostYourOwn =>
      pick(en: 'Host your own event', hinglish: 'Apna event host karo');

  String get hostForNine => pick(
    en: 'Become an organiser for just ₹9 — anyone can host',
    hinglish: 'Sirf ₹9 mein organiser bano — koi bhi host kar sakta hai',
  );

  /// Runs across the page between the first event and the rest.
  String get ribbon => pick(
    en: 'Dress up. Show up. Stay late.',
    hinglish: 'Saj-dhaj ke aao. Der tak ruko.',
  );

  /// The city chip that shows events in every city.
  String get allCities => pick(en: 'All', hinglish: 'Sab');

  /// The events list (or Home's party rail) didn't load.
  String get listLoadFailed =>
      pick(en: 'Couldn’t load events', hinglish: 'Events load nahi hue');

  String get noneAnywhere =>
      pick(en: 'No events yet', hinglish: 'Abhi koi event nahi');

  String noneIn(String city) => pick(
    en: 'No events in $city yet',
    hinglish: '$city mein abhi koi event nahi',
  );

  /// Under an empty list.
  String get beFirstToHost => pick(
    en: 'Be the first to host one. An organiser pass is just ₹9.',
    hinglish: 'Pehla event tum host karo. Organiser pass sirf ₹9 ka hai.',
  );

  /// How many tickets are sold.
  String going(int count) =>
      pick(en: '$count going', hinglish: '$count ja rahe hain');

  /// The Nearby feature's name, the same in both languages.
  String get nearby => pick(en: 'Nearby', hinglish: 'Nearby');

  // ── Event card ─────────────────────────────────────────────────────────

  String get free => pick(en: 'Free', hinglish: 'Free');

  /// Only when few are left.
  String spotsLeft(int count) => pick(
    en: 'Only $count spot${count == 1 ? '' : 's'} left',
    hinglish: 'Sirf $count spot${count == 1 ? '' : 's'} bache',
  );

  String spotsRemaining(int count) => pick(
    en: '$count spot${count == 1 ? '' : 's'} left',
    hinglish: '$count spot${count == 1 ? '' : 's'} bache',
  );

  String get soldOut => pick(en: 'Sold out', hinglish: 'Sold out');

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

  String get houseRules => pick(en: 'House rules', hinglish: 'House rules');

  String ticketCount(int count) => pick(
    en: '$count ticket${count == 1 ? '' : 's'}',
    hinglish: '$count ticket',
  );

  // Choosing how many tickets.
  String get tickets => pick(en: 'Tickets', hinglish: 'Tickets');
  String ticketsFor(int people) => pick(
    en: 'For $people ${people == 1 ? 'person' : 'people'}',
    hinglish: '$people ${people == 1 ? 'insaan' : 'logon'} ke liye',
  );
  String maxTickets(int max) => pick(
    en: 'Up to $max in one booking',
    hinglish: 'Ek booking mein $max tak',
  );
  String get fewerTickets =>
      pick(en: 'Fewer tickets', hinglish: 'Ticket kam karo');
  String get moreTickets => pick(en: 'More tickets', hinglish: 'Ticket badhao');

  String get share =>
      pick(en: 'Share this event', hinglish: 'Ye event share karo');

  /// What the share sheet sends: "Garba night — Sat 5 Jan, 7:30 PM, …".
  String shareText(String title, String when, String place) => pick(
    en: '$title — $when, $place. I found it on Relaxxify.',
    hinglish: '$title — $when, $place. Relaxxify pe mila.',
  );

  String get book => pick(en: 'Book', hinglish: 'Book karo');

  String get ticketBooked => pick(
    en: 'Ticket booked! QR sent by SMS.',
    hinglish: 'Ticket book ho gaya! QR SMS pe bhej diya hai.',
  );

  /// What the payment sheet says a ticket payment is for.
  String ticketPaymentDescription(String ticketCode) => pick(
    en: 'Relaxxify event ticket $ticketCode',
    hinglish: 'Relaxxify event ticket $ticketCode',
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
        'events, set your own ticket price, and sell tickets to the Relaxxify '
        'community.',
    hinglish:
        '₹9 ka organiser pass 30 din tak chalta hai. Events banao aur publish '
        'karo, ticket ki price khud set karo, aur Relaxxify community ko tickets '
        'becho.',
  );

  /// On the pass itself: its price and how long it lasts.
  String get passPrice => pick(en: '₹9', hinglish: '₹9');
  String get passLength => pick(en: '30 days', hinglish: '30 din');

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
    en: 'Relaxxify event organiser pass',
    hinglish: 'Relaxxify event organiser pass',
  );

  /// The pass is paid for and active.
  String get passActive => pick(
    en: 'You can now organise events!',
    hinglish: 'Pass active ho gaya — ab events organise karo!',
  );

  // ── New event form ─────────────────────────────────────────────────────

  // The form's steps; the third is [tickets].
  String get stepWhat =>
      pick(en: 'What are you hosting?', hinglish: 'Kya host kar rahe ho?');
  String get stepWhereWhen =>
      pick(en: 'Where and when', hinglish: 'Kahan aur kab');

  /// The ticket at the top of the form, which fills in as you type.
  String get yourEventHere =>
      pick(en: 'Your night, your name', hinglish: 'Tumhari raat, tumhara naam');

  // Field labels.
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

  // ── Your events and the door (plain: staff read it in a hurry) ─────────

  String get myEvents => pick(en: 'Your events', hinglish: 'Tumhare events');

  String get myEventsHint => pick(
    en: 'Tickets sold and entry at the door',
    hinglish: 'Kitne tickets bike aur gate pe entry',
  );

  String get noHosted =>
      pick(en: 'No events yet', hinglish: 'Abhi koi event nahi');

  String get noHostedHint => pick(
    en: 'Publish an event and its tickets and door show up here.',
    hinglish: 'Event publish karo, uske tickets aur entry yahan dikhenge.',
  );

  String get hostedPast => pick(en: 'Past events', hinglish: 'Purane events');

  /// People let in, out of people with a paid ticket.
  String insideOf(int inside, int sold) => pick(
    en: '$inside of $sold inside',
    hinglish: '$sold mein se $inside andar',
  );

  String get door => pick(en: 'Door check-in', hinglish: 'Gate pe entry');

  String get ticketCodeLabel =>
      pick(en: 'Code on the ticket', hinglish: 'Ticket ka code');
  String get ticketCodeHint =>
      pick(en: 'e.g. EV-7K2M9QXP', hinglish: 'jaise EV-7K2M9QXP');
  String get ticketCodeMissing =>
      pick(en: 'Type the ticket code', hinglish: 'Ticket ka code likho');

  String get letIn => pick(en: 'Check ticket', hinglish: 'Ticket check karo');

  String doorWelcome(String name) =>
      pick(en: 'Let $name in', hinglish: '$name ko andar aane do');

  String doorPeople(int n) => pick(
    en: n == 1 ? '1 person on this ticket' : '$n people on this ticket',
    hinglish: n == 1 ? 'Is ticket pe 1 insaan' : 'Is ticket pe $n log',
  );

  String get doorStop =>
      pick(en: 'Don’t let in', hinglish: 'Andar mat aane do');

  /// No answer from the server, so nobody was checked in.
  String get doorNotChecked =>
      pick(en: 'Couldn’t check', hinglish: 'Check nahi hua');

  String get doorNotATicket => pick(
    en: 'No ticket has this code. Read it again.',
    hinglish: 'Is code ka koi ticket nahi. Dobara dekho.',
  );
  String get doorOtherEvent => pick(
    en: 'This ticket is for a different event.',
    hinglish: 'Ye ticket kisi aur event ka hai.',
  );
  String get doorAlreadyIn => pick(
    en: 'This ticket was already used.',
    hinglish: 'Ye ticket pehle use ho chuka hai.',
  );
  String get doorNotValid => pick(
    en: 'This ticket isn’t paid for, or it was cancelled.',
    hinglish: 'Is ticket ka payment nahi hua, ya cancel ho gaya.',
  );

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

  String get nobodyVisibleTitle =>
      pick(en: 'Just you for now', hinglish: 'Abhi sirf tum ho');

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
