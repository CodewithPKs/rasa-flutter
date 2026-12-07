import '../localized_strings.dart';

/// Words on the bottom tab bar, in English and Hinglish. The tabs keep the
/// names the rest of the app points to ("Me → Language").
class ShellStrings extends LocalizedStrings {
  const ShellStrings(super.language);

  String get home => pick(en: 'Home', hinglish: 'Home');
  String get spa => pick(en: 'Spa', hinglish: 'Spa');

  /// The raised heart in the middle; it shows no label.
  String get discover => pick(en: 'Discover', hinglish: 'Discover');
  String get events => pick(en: 'Events', hinglish: 'Events');
  String get me => pick(en: 'Me', hinglish: 'Me');
}
