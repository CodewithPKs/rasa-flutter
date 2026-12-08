import '../../domain/entities/saved_place.dart';

class SavedPlaceModel {
  const SavedPlaceModel({
    required this.kind,
    required this.id,
    required this.title,
    required this.place,
    required this.photo,
  });

  factory SavedPlaceModel.fromJson(Map<String, dynamic> json) =>
      SavedPlaceModel(
        kind: json['kind'] as String? ?? '',
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        place: json['place'] as String? ?? '',
        photo: json['photo'] as String? ?? '',
      );

  factory SavedPlaceModel.fromEntity(SavedPlace p) => SavedPlaceModel(
    kind: p.kind.name,
    id: p.id,
    title: p.title,
    place: p.place,
    photo: p.photo,
  );

  final String kind;
  final String id;
  final String title;
  final String place;
  final String photo;

  /// Whether this build knows the kind and the row has an id.
  bool get isValid =>
      id.isNotEmpty && PlaceKind.values.any((k) => k.name == kind);

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'id': id,
    'title': title,
    'place': place,
    'photo': photo,
  };

  SavedPlace toEntity() => SavedPlace(
    kind: PlaceKind.values.byName(kind),
    id: id,
    title: title,
    place: place,
    photo: photo,
  );
}
