part of 'appearance_bloc.dart';

/// Events are plain classes (never Equatable), per the architecture rules.
sealed class AppearanceEvent {
  const AppearanceEvent();
}

/// Fired once at start-up to load the saved look.
class AppearanceStarted extends AppearanceEvent {
  const AppearanceStarted();
}

/// The user picked [appearance] in the appearance sheet.
class AppearanceChanged extends AppearanceEvent {
  const AppearanceChanged(this.appearance);
  final AppAppearance appearance;
}
