import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/auth/data/models/auth_user_model.dart';

void main() {
  test('AuthUserModel round-trips fromJson → entity → model → toJson', () {
    const original = {
      'id': 'u1',
      'phone': '919425876738',
      'roles': ['user', 'partner'],
      'city': 'Indore',
      'coins': 40,
      'isPlus': true,
    };

    final model = AuthUserModel.fromJson(original);
    final roundTripped = AuthUserModel.fromEntity(model.toEntity()).toJson();

    expect(roundTripped, original);
  });

  test('AuthUserModel tolerates a missing/partial payload', () {
    final model = AuthUserModel.fromJson(const {'phone': '91999'});
    final entity = model.toEntity();
    expect(entity.phone, '91999');
    expect(entity.roles, isEmpty);
    expect(entity.coins, 0);
    expect(entity.isPlus, false);
  });
}
