import '../entities/spa.dart';

/// How the spa list is ordered.
enum SpaSort { nearest, topRated }

/// [spas] in [sort] order. Equal ones keep the server's order, and a spa
/// with no distance or no rating comes last.
List<Spa> sortSpas(List<Spa> spas, SpaSort sort) {
  final order = {for (var i = 0; i < spas.length; i++) spas[i]: i};
  int compare(Spa a, Spa b) => switch (sort) {
    SpaSort.nearest => (a.distanceMeters ?? double.infinity).compareTo(
      b.distanceMeters ?? double.infinity,
    ),
    SpaSort.topRated =>
      a.ratingAvg != b.ratingAvg
          ? b.ratingAvg.compareTo(a.ratingAvg)
          : b.ratingCount.compareTo(a.ratingCount),
  };
  return [...spas]..sort((a, b) {
    final c = compare(a, b);
    return c != 0 ? c : order[a]!.compareTo(order[b]!);
  });
}
