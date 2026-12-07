import '../app_language.dart';
import '../localized_strings.dart';

/// Words on the language picker, in English and Hinglish.
class LanguageStrings extends LocalizedStrings {
  const LanguageStrings(super.language);

  String get title => pick(en: 'App language', hinglish: 'App ki bhasha');

  /// The row on the Me tab that opens the picker.
  String get rowLabel => pick(en: 'Language', hinglish: 'Bhasha');

  /// Each language's own name, the same in both languages.
  String nameOf(AppLanguage l) => switch (l) {
    AppLanguage.english => 'English',
    AppLanguage.hinglish => 'Hinglish',
  };

  /// A sample line in that language, so people can tell them apart.
  String sampleOf(AppLanguage l) => switch (l) {
    AppLanguage.english => "What's the plan today? 😎",
    AppLanguage.hinglish => 'Aaj ka plan kya hai? 😎',
  };

  String switched(AppLanguage l) => switch (l) {
    AppLanguage.english => 'Switched to English ✨',
    AppLanguage.hinglish => 'Ab Hinglish mein baat hogi ✨',
  };
}
