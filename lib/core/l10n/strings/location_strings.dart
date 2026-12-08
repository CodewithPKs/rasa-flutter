import '../localized_strings.dart';

/// Words on the location and city picker, in English and Hinglish. City and
/// state names are data and are never translated.
class LocationStrings extends LocalizedStrings {
  const LocationStrings(super.language);

  /// A GPS location inside coverage, e.g. "Near you · Indore".
  String nearYou(String city) =>
      pick(en: 'Near you · $city', hinglish: 'Tere paas · $city');

  // ---------------------------------------------------------------- onboarding

  String get whereAreYou =>
      pick(en: 'Where are you?', hinglish: 'Tu kahan hai?');

  String get whyLocation => pick(
    en:
        "Share your location and we'll show you spas, rooms and parties "
        'nearby. Your exact location is never shown to anyone.',
    hinglish:
        'Location de, hum tere paas ke spas, rooms aur parties dikhayenge. '
        'Tera exact location kabhi kisi ko nahi dikhta.',
  );

  String get useCurrentLocation =>
      pick(en: 'Use my current location', hinglish: 'Meri location use karo');

  String get orPickCity =>
      pick(en: 'or pick a city', hinglish: 'ya city pick kar');

  // ---------------------------------------------------------------- switcher

  String get exploreWhere =>
      pick(en: 'Where to next?', hinglish: 'Kahan chalna hai?');

  /// The sheet that picks one city, e.g. where an event happens.
  String get chooseCity => pick(en: 'Choose a city', hinglish: 'City chuno');

  // ---------------------------------------------------------------- city list

  String get searchCity => pick(
    en: 'Search any city in India',
    hinglish: 'India ka koi bhi city search karo',
  );

  String get popularCities =>
      pick(en: 'Popular cities', hinglish: 'Popular cities');

  String get noCityMatch => pick(
    en:
        'No city by that name yet. Pick the nearest one — feeds show '
        'what’s closest to you.',
    hinglish:
        'Is naam ka city abhi list mein nahi hai. Sabse paas wala chun lo — '
        'feeds wahi dikhate hain jo tere sabse paas hai.',
  );

  // ---------------------------------------------------------------- errors

  /// Location permission was refused for good.
  String get permissionBlocked => pick(
    en:
        'Location is blocked for Relaxxify — enable it in Settings, or pick your '
        'city below.',
    hinglish:
        'Relaxxify ke liye location block hai — Settings mein on karo, ya neeche '
        'apna city chuno.',
  );

  /// Location permission was refused this time.
  String get permissionDenied => pick(
    en: 'No worries — pick your city below 👇',
    hinglish: 'Koi baat nahi — neeche apna city chun lo 👇',
  );

  String get locationOff => pick(
    en: "Your phone's location is off — turn it on, or pick a city 👇",
    hinglish: 'Phone ka location off hai — turn it on, ya city pick kar lo 👇',
  );

  String get locationUnavailable => pick(
    en: "Couldn't find your location — pick a city 👇",
    hinglish: 'Location nahi mil paayi — city pick kar lo 👇',
  );
}
