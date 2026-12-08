import '../localized_strings.dart';

/// Words on the Explore tab and its search, in English and Hinglish. The
/// user's name and city come in as values and are never translated.
class HomeStrings extends LocalizedStrings {
  const HomeStrings(super.language);

  /// The big hello at [hour] (0 to 23); [firstName] is empty until the
  /// profile has a name.
  String greeting(String firstName, int hour) {
    final hello = pick(
      en: hour < 5
          ? 'Good evening'
          : hour < 12
          ? 'Good morning'
          : hour < 17
          ? 'Good afternoon'
          : 'Good evening',
      hinglish: 'Kya scene hai',
    );
    return firstName.isEmpty
        ? pick(en: hello, hinglish: '$hello?')
        : pick(en: '$hello, $firstName', hinglish: '$hello, $firstName?');
  }

  String planIn(String city) => pick(
    en: 'What’s the plan in $city today?',
    hinglish: 'Aaj $city mein kya plan hai?',
  );

  // ── Sections at the top ────────────────────────────────────────────────

  String get forYou => pick(en: 'For you', hinglish: 'For you');
  String get spas => pick(en: 'Spas', hinglish: 'Spas');
  String get events => pick(en: 'Events', hinglish: 'Events');
  String get stays => pick(en: 'Stays', hinglish: 'Stays');

  String get safety => pick(en: 'Safety', hinglish: 'Safety');

  // ── Lead story ─────────────────────────────────────────────────────────

  /// The way into Discover.
  String get meetTitle => pick(
    en: 'Who sets you\non fire tonight?',
    hinglish: 'Aaj raat kaun\naag lagayega?',
  );

  String newPeopleIn(String city) =>
      pick(en: 'New people in $city', hinglish: '$city ke naye log');

  /// The posters after the lead story, one for each section.
  String get posterEvents => pick(
    en: 'Dance close.\nStay late.',
    hinglish: 'Paas aake naacho.\nDer tak ruko.',
  );
  String get posterStays => pick(
    en: 'One door.\nJust you two.',
    hinglish: 'Ek darwaza.\nBas tum dono.',
  );
  String get posterSpas => pick(
    en: 'Let the whole\nweek go.',
    hinglish: 'Poore hafte ki\nthakaan utaro.',
  );

  String eventsIn(String city) =>
      pick(en: 'Events in $city', hinglish: '$city ke events');
  String staysIn(String city) =>
      pick(en: 'Private stays in $city', hinglish: '$city ke private stays');
  String spasIn(String city) =>
      pick(en: 'Spas in $city', hinglish: '$city ke spas');

  // ── Profile nudge ──────────────────────────────────────────────────────

  String get nudgeTitle => pick(
    en: 'Finish your profile to start matching',
    hinglish: 'Profile complete kar, matching unlock kar',
  );

  String get nudgeBody => pick(
    en: 'Pics + bio + vibes = more matches',
    hinglish: 'Pics + bio + vibes = zyada matches',
  );

  // ── Rails ──────────────────────────────────────────────────────────────

  String get seeAll => pick(en: 'See all', hinglish: 'Sab dekho');

  String get spasNearYou => pick(en: 'Spas near you', hinglish: 'Paas ke spas');

  String noSpasIn(String city) => pick(
    en: 'No spas in $city yet. They’re on the way.',
    hinglish: '$city mein abhi koi spa nahi. Jald aa rahe hain.',
  );

  String get partiesNearYou =>
      pick(en: 'On the calendar', hinglish: 'Aage kya hai');

  String noPartiesIn(String city) => pick(
    en: 'No events in $city yet. Host the first one.',
    hinglish: '$city mein abhi koi party nahi. Pehli tu hi host kar.',
  );

  String get roomsNearYou =>
      pick(en: 'Stay the night', hinglish: 'Raat yahin ruko');

  String noStaysIn(String city) => pick(
    en: 'No homes in $city yet. You could be the first host.',
    hinglish: '$city mein abhi koi ghar nahi. Pehla host tu ban sakta hai.',
  );

  /// When the city has no spas, events or homes at all.
  String arrivingIn(String city) => pick(
    en: 'Relaxxify is just arriving\nin $city',
    hinglish: '$city mein Relaxxify\nbas aa hi raha hai',
  );

  String get arrivingBody => pick(
    en: 'No spas, events or homes here yet. Look around another city meanwhile.',
    hinglish:
        'Yahan abhi koi spa, event ya ghar nahi hai. Tab tak doosri city dekho.',
  );

  String get changeCity => pick(en: 'Change city', hinglish: 'City badlo');

  // ── ₹9 organiser pass ──────────────────────────────────────────────────

  String get hostBannerTitle => pick(
    en: 'Host your own event for\u00A0₹9',
    hinglish: 'Khud ki party host kar, sirf ₹9',
  );

  String get hostBannerBody => pick(
    en: 'Open mic, game night, trek. Build your crowd.',
    hinglish: 'Open mic, game night, trek. Apna crowd bana.',
  );

  // ── Search ─────────────────────────────────────────────────────────────

  String get searchHint =>
      pick(en: 'Spas, events, stays', hinglish: 'Spas, events, stays');

  String searchStart(String city) => pick(
    en: 'Search everything in $city by name or area.',
    hinglish: '$city mein naam ya area se kuch bhi dhoondo.',
  );

  String noResultsTitle(String query) => pick(
    en: 'Nothing for “$query”',
    hinglish: '“$query” ke liye kuch nahi mila',
  );

  String get noResultsBody => pick(
    en: 'Try a shorter name or an area.',
    hinglish: 'Chhota naam ya area try karo.',
  );
}
