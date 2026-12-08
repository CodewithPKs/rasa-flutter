part of 'saved_bloc.dart';

class SavedState extends Equatable {
  const SavedState({this.shelf = const PlaceShelf()});

  final PlaceShelf shelf;

  SavedState copyWith({PlaceShelf? shelf}) =>
      SavedState(shelf: shelf ?? this.shelf);

  @override
  List<Object?> get props => [shelf];
}
