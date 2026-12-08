import 'package:rasa/features/saved/domain/entities/saved_place.dart';

/// The [places] whose name or area contains every word of [query]; names that
/// start with it come first.
List<SavedPlace> searchPlaces(List<SavedPlace> places, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final words = q.split(RegExp(r'\s+'));
  final found = [
    for (final p in places)
      if (words.every('${p.title} ${p.place}'.toLowerCase().contains)) p,
  ];
  bool starts(SavedPlace p) => p.title.toLowerCase().startsWith(q);
  return [...found.where(starts), ...found.where((p) => !starts(p))];
}
