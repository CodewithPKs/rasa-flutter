import 'app_language.dart';

/// The base of every feature's words (`lib/core/l10n/strings/`). Each entry
/// gives both languages side by side through [pick], so a missing
/// translation does not compile.
///
/// ```dart
/// String get bookNow => pick(en: 'Book now', hinglish: 'Book karo');
/// String slotsLeft(int n) => pick(en: '$n slots left', hinglish: '$n slots bache');
/// ```
abstract class LocalizedStrings {
  const LocalizedStrings(this.language);

  final AppLanguage language;

  /// The [en] or [hinglish] text, whichever the user picked.
  String pick({required String en, required String hinglish}) =>
      language == AppLanguage.english ? en : hinglish;
}
