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
    expect(spa.workingHours, isEmpty);
    // No badge unless head office checked the licence document.
    expect(spa.licenceVerified, isFalse);
  });

  test('working hours parse and round-trip unchanged', () {
    const json = {
      '_id': 's4',
      'name': 'Opal Spa',
      'description': 'Calm day spa',
      'city': 'Bhopal',
      'area': 'Arera Colony',
      'addressLine': '1st Floor',
      'photos': ['https://cdn/a.jpg', 'https://cdn/b.jpg'],
      'homeVisitAvailable': false,
      'coupleFriendly': true,
      'ratingAvg': 0.0,
      'ratingCount': 0,
      'licenceNo': 'L-1',
      'licenceVerified': true,
      'amenities': ['Steam'],
      'workingHours': [
        {'weekday': 0, 'open': '10:00', 'close': '20:00', 'closed': true},
        {'weekday': 1, 'open': '10:00', 'close': '20:00', 'closed': false},
      ],
    };
    final spa = SpaModel.fromJson(json).toEntity();
    expect(spa.workingHours.length, 2);
    expect(spa.workingHours.first.closed, true);
    expect(spa.workingHours.last.open, '10:00');
    expect(spa.licenceVerified, isTrue);
    expect(SpaModel.fromEntity(spa).toJson(), json);
  });
}
