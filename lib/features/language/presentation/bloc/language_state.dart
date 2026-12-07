part of 'language_bloc.dart';

class LanguageState extends Equatable {
  const LanguageState({this.language = AppLanguage.english});

  /// English until the saved choice is loaded or the user picks another.
  final AppLanguage language;

  LanguageState copyWith({AppLanguage? language}) =>
      LanguageState(language: language ?? this.language);

  @override
  List<Object?> get props => [language];
}
