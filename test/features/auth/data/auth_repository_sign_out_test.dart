import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/sign_out_hooks.dart';
import 'package:rasa/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:rasa/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rasa/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_networking.dart';
import '../../../helpers/fake_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNetworking networking;
  late FakeSecureStorage secure;
  late AuthLocalDataSourceImpl local;
  late List<String> ran;
  late AuthRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PrefUtils();
    await prefs.init();
    await prefs.clearAll();
    networking = FakeNetworking()
      ..response = const SuccessResponse(
        successMessage: 'ok',
        statusCode: '200',
        data: <String, dynamic>{},
        rawData: <String, dynamic>{'success': true},
      );
    secure = FakeSecureStorage();
    local = AuthLocalDataSourceImpl(secureStorage: secure, prefs: prefs);
    ran = [];
    repo = AuthRepositoryImpl(
      remote: AuthRemoteDataSourceImpl(networking: networking),
      local: local,
      signOutHooks: SignOutHooks()..add(() async => ran.add('dost')),
    );
  });

  test('sign-out clears the session, then runs every sign-out hook', () async {
    final result = await repo.signOut();

    expect(result.isRight(), isTrue);
    expect(ran, ['dost']);
    expect(await local.readAccessToken(), isNull);
    expect(networking.lastCall.endpoint, contains('/auth/logout'));
  });

  test('sign-out without hooks still works (older wiring)', () async {
    final plain = AuthRepositoryImpl(
      remote: AuthRemoteDataSourceImpl(networking: networking),
      local: local,
    );

    expect((await plain.signOut()).isRight(), isTrue);
    expect(ran, isEmpty);
  });
}
