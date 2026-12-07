import '../localized_strings.dart';

/// Words on the Home tab, in English and Hinglish. The user's name and city
/// come in as values and are never translated.
class HomeStrings extends LocalizedStrings {
  const HomeStrings(super.language);

  /// The big hello; [firstName] is empty until the profile has a name.
  String greeting(String firstName) => firstName.isEmpty
      ? pick(en: 'What’s up? 😎', hinglish: 'Kya scene hai? 😎')
      : pick(
          en: 'What’s up, $firstName? 😎',
          hinglish: 'Kya scene hai, $firstName? 😎',
        );

  String planIn(String city) => pick(
    en: 'What’s the plan in $city today?',
    hinglish: 'Aaj $city mein kya plan hai?',
  );

  // ── Profile nudge ──────────────────────────────────────────────────────

  String get nudgeTitle => pick(
    en: 'Finish your profile, unlock matching 🔓',
    hinglish: 'Profile complete kar, matching unlock kar 🔓',
  );

  String get nudgeBody => pick(
    en: 'Pics + bio + vibes = more matches',
    hinglish: 'Pics + bio + vibes = zyada matches',
  );

  // ── The big tiles ──────────────────────────────────────────────────────

  String get findMatch => pick(en: 'Find a match', hinglish: 'Match dhoondo');

  String newPeopleIn(String city) =>
      pick(en: 'New people in $city', hinglish: '$city ke naye log');

  String get spaTime => pick(en: 'Spa time', hinglish: 'Spa time');

  String get licensedSpasNearYou =>
      pick(en: 'Licensed spas near you', hinglish: 'Paas ke licensed spas');

  String get partyScene => pick(en: 'Party scene', hinglish: 'Party scene');

  String partiesIn(String city) => pick(
    en: 'Parties, mixers and meetups in $city',
    hinglish: '$city ki parties, mixers aur meetups',
  );

  // ── Rails ──────────────────────────────────────────────────────────────

  String get seeAll => pick(en: 'See all', hinglish: 'Sab dekho');

  String get spasNearYou =>
      pick(en: 'Spas near you 🌿', hinglish: 'Paas ke spas 🌿');

  String noSpasIn(String city) => pick(
    en: 'No spas in $city yet — coming soon 🌱',
    hinglish: '$city mein abhi koi spa nahi — jald aa rahe hain 🌱',
  );

  String get partiesNearYou =>
      pick(en: 'Parties near you 🎉', hinglish: 'Paas ki parties 🎉');

  String noPartiesIn(String city) => pick(
    en: 'No parties in $city yet 😴 — host the first one!',
    hinglish: '$city mein abhi koi party nahi 😴 — pehli tu hi host kar!',
  );

  String get roomsNearYou =>
      pick(en: 'Rooms near you 🛏️', hinglish: 'Paas ke rooms 🛏️');

  String get homesNearYou => pick(
    en: 'Homes & rooms near you 🏡',
    hinglish: 'Paas ke homes aur rooms 🏡',
  );

  String get homesNearYouHint => pick(
    en: 'Verified hosts · book a night, or host your own',
    hinglish: 'Verified hosts · ek raat book karo, ya khud host karo',
  );

  /// A room's price, e.g. "₹2499 / night · Plus".
  String pricePerNight(String price) =>
      pick(en: '$price / night · Plus', hinglish: '$price / raat · Plus');

  // ── ₹9 organiser pass ──────────────────────────────────────────────────

  String get hostBannerTitle => pick(
    en: 'Host your own party — just ₹9',
    hinglish: 'Khud ki party host kar — sirf ₹9',
  );

  String get hostBannerBody => pick(
    en: 'Open mic, game night, trek — build your crowd 🎉',
    hinglish: 'Open mic, game night, trek — apna crowd bana 🎉',
  );
}
