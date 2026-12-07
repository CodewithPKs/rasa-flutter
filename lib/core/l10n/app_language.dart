/// The languages the app speaks. English is the default; Hinglish is Hindi
/// written in English letters. Both use the same Gen-Z voice (see AGENTS.md,
/// section 23). The choice is kept on the phone only.
enum AppLanguage {
  english('en'),
  hinglish('hinglish');

  const AppLanguage(this.code);

  /// Saved in `PrefUtils` and sent to the API as the `X-App-Language` header.
  final String code;

  /// The language saved as [code]; English when it is missing or unknown.
  static AppLanguage fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => english);
}
