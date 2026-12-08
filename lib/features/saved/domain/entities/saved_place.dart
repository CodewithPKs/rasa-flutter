import 'package:equatable/equatable.dart';

enum PlaceKind { spa, event, stay }

/// A spa, event or stay the user saved or opened: just enough to show a card
/// and open the real page, which loads fresh details.
class SavedPlace extends Equatable {
  const SavedPlace({
    required this.kind,
    required this.id,
    required this.title,
    this.place = '',
    this.photo = '',
  });

  final PlaceKind kind;
  final String id;
  final String title;

  /// Area and city, or the venue.
  final String place;
  final String photo;

  /// Whether [other] is the same listing, even if its title has changed.
  bool isSameAs(SavedPlace other) => kind == other.kind && id == other.id;

  @override
  List<Object?> get props => [kind, id, title, place, photo];
}

/// Both lists, newest first.
class PlaceShelf extends Equatable {
  const PlaceShelf({this.saved = const [], this.recent = const []});

  final List<SavedPlace> saved;
  final List<SavedPlace> recent;

  bool isSaved(PlaceKind kind, String id) =>
      saved.any((p) => p.kind == kind && p.id == id);

  @override
  List<Object?> get props => [saved, recent];
}
