import '../localized_strings.dart';

/// Words of the appearance picker, in English and Hinglish.
class AppearanceStrings extends LocalizedStrings {
  const AppearanceStrings(super.language);

  String get title => pick(en: 'Appearance', hinglish: 'App ka look');

  /// A look's name, by `AppAppearance.code`.
  String nameOf(String code) => switch (code) {
    'light' => pick(en: 'Light', hinglish: 'Light'),
    'dark' => pick(en: 'Dark', hinglish: 'Dark'),
    _ => pick(en: 'Same as phone', hinglish: 'Phone jaisa'),
  };
}
