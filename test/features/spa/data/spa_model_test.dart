import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/spa/data/models/spa_model.dart';

void main() {
  test('SpaModel parses the browse payload and derives distance', () {
    final model = SpaModel.fromJson(const {
      '_id': 's1',
      'name': 'Neem Tree Wellness',
      'city': 'Indore',
      'area': 'Vijay Nagar',
      'photos': ['https://cdn/x.jpg'],
      'homeVisitAvailable': true,
      'ratingAvg': 4.8,
      'ratingCount': 412,
      'licenceNo': 'IMC/SPA/2291',
      'distanceMeters': 1800,
    });
    final spa = model.toEntity();
    expect(spa.name, 'Neem Tree Wellness');
    expect(spa.firstPhoto, 'https://cdn/x.jpg');
    expect(spa.homeVisitAvailable, true);
    expect(spa.distanceKm, closeTo(1.8, 0.001));
  });

  test('SpaModel round-trips entity → model → json', () {
    final model = SpaModel.fromJson(const {
      '_id': 's2',
      'name': 'Aranya',
      'city': 'Indore',
      'area': 'Palasia',
      'photos': <String>[],
      'ratingAvg': 4.6,
      'ratingCount': 268,
      'licenceNo': 'X',
      'amenities': ['Steam', 'Parking'],
    });
    final again = SpaModel.fromEntity(model.toEntity()).toJson();
    expect(again['_id'], 's2');
    expect(again['name'], 'Aranya');
    expect(again['ratingAvg'], 4.6);
    expect(again['amenities'], ['Steam', 'Parking']);
  });

  test('facilities default to none when the API omits them', () {
    final spa = SpaModel.fromJson(const {'_id': 's3', 'name': 'N'}).toEntity();
    expect(spa.amenities, isEmpty);
  });
}
