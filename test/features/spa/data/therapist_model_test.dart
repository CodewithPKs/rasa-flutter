import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/spa/data/models/therapist_model.dart';

void main() {
  test('parses the public therapist fields', () {
    final t = TherapistModel.fromJson(const {
      'name': 'Anjali',
      'gender': 'female',
      'languages': ['Hindi', 'English'],
      'specialities': ['Swedish', 'Facial'],
      'experienceYears': 5,
    }).toEntity();
    expect(t.name, 'Anjali');
    expect(t.photo, '');
    expect(t.specialities, ['Swedish', 'Facial']);
    expect(t.experienceYears, 5);
  });

  test('missing skills and experience default to empty', () {
    final t = TherapistModel.fromJson(const {
      'name': 'Lady',
      'gender': 'female',
    }).toEntity();
    expect(t.languages, isEmpty);
    expect(t.specialities, isEmpty);
    expect(t.experienceYears, 0);
  });

  test('round-trips json → entity → json unchanged', () {
    const json = {
      'name': 'Rahul',
      'gender': 'male',
      'photo': 'https://cdn/r.jpg',
      'languages': ['Hindi'],
      'specialities': ['Deep tissue'],
      'experienceYears': 6,
    };
    final again = TherapistModel.fromEntity(
      TherapistModel.fromJson(json).toEntity(),
    ).toJson();
    expect(again, json);
  });
}
