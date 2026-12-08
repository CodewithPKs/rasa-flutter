/// How the app looks: light, dark, or whatever the phone is set to.
enum AppAppearance {
  system('system'),
  light('light'),
  dark('dark');

  const AppAppearance(this.code);

  /// The value kept on the phone.
  final String code;

  /// Unknown or missing codes are dark: Rasa is a night app.
  static AppAppearance fromCode(String? code) => values.firstWhere(
    (a) => a.code == code,
    orElse: () => AppAppearance.dark,
  );
}
