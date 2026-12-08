import '../localized_strings.dart';

/// Words on the bottom tab bar, in English and Hinglish.
class ShellStrings extends LocalizedStrings {
  const ShellStrings(super.language);

  String get explore => pick(en: 'Explore', hinglish: 'Explore');
  String get discover => pick(en: 'Discover', hinglish: 'Discover');
  String get bookings => pick(en: 'Bookings', hinglish: 'Bookings');
  String get messages => pick(en: 'Messages', hinglish: 'Messages');
  String get profile => pick(en: 'Profile', hinglish: 'Profile');
}
