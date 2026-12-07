part of 'language_bloc.dart';

/// Events are plain classes (never Equatable), per the architecture rules.
sealed class LanguageEvent {
  const LanguageEvent();
}

/// Fired once at start-up to load the saved language.
class LanguageStarted extends LanguageEvent {
  const LanguageStarted();
}

/// The user picked [language] in the language sheet.
class LanguageChanged extends LanguageEvent {
  const LanguageChanged(this.language);
  final AppLanguage language;
}
