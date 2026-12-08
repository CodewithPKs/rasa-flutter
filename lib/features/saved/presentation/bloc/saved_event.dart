part of 'saved_bloc.dart';

sealed class SavedEvent {
  const SavedEvent();
}

/// Reads the lists from the phone: at start-up and when the user changes.
class SavedStarted extends SavedEvent {
  const SavedStarted();
}

/// The heart on [place] was tapped.
class SavedToggled extends SavedEvent {
  const SavedToggled(this.place);
  final SavedPlace place;
}

/// The page of [place] was opened.
class PlaceOpened extends SavedEvent {
  const PlaceOpened(this.place);
  final SavedPlace place;
}
