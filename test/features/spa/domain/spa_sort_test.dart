import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/utils/spa_sort.dart';

Spa _spa(String id, {double? meters, double rating = 0, int count = 0}) => Spa(
  id: id,
  name: id,
  description: '',
  city: '',
  area: '',
  addressLine: '',
  photos: const [],
  homeVisitAvailable: false,
  coupleFriendly: false,
  ratingAvg: rating,
  ratingCount: count,
  licenceNo: '',
  distanceMeters: meters,
);

void main() {
  List<String> ids(List<Spa> spas, SpaSort sort) => [
    for (final s in sortSpas(spas, sort)) s.id,
  ];

  test('nearest first; unknown distances last, in the server’s order', () {
    final spas = [
      _spa('x'),
      _spa('far', meters: 900),
      _spa('y'),
      _spa('near', meters: 100),
    ];
    expect(ids(spas, SpaSort.nearest), ['near', 'far', 'x', 'y']);
    expect(spas.first.id, 'x', reason: 'the list itself is untouched');
  });

  test('top rated first; equal scores by how many rated', () {
    final spas = [
      _spa('new'),
      _spa('few', rating: 4.8, count: 3),
      _spa('many', rating: 4.8, count: 90),
      _spa('ok', rating: 4, count: 500),
    ];
    expect(ids(spas, SpaSort.topRated), ['many', 'few', 'ok', 'new']);
  });
}
