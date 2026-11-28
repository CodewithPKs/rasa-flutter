import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/features/auth/data/datasources/auth_remote_data_source.dart';

import '../../../helpers/fake_networking.dart';

SuccessResponse success(Map<String, dynamic> data) => SuccessResponse(
  successMessage: 'ok',
  statusCode: '200',
  data: data,
  rawData: {'success': true, 'data': data},
);

void main() {
  late FakeNetworking networking;
  late AuthRemoteDataSource dataSource;

  setUp(() {
    networking = FakeNetworking();
    dataSource = AuthRemoteDataSourceImpl(networking: networking);
  });

  test('requestOtp returns the dev code from the envelope', () async {
    networking.response = success({'sent': true, 'devCode': '112233'});
    final code = await dataSource.requestOtp('919425876738');
    expect(code, '112233');
    expect(networking.lastCall.endpoint, contains('/auth/otp/request'));
  });

  test('verifyOtp parses the session', () async {
    networking.response = success({
      'accessToken': 'acc',
      'refreshToken': 'ref',
      'isNewUser': true,
      'user': {
        'id': 'u1',
        'phone': '919425876738',
        'roles': ['user'],
      },
    });
    final session = await dataSource.verifyOtp(
      phone: '919425876738',
      code: '123456',
      ageConfirmed: true,
    );
    expect(session.accessToken, 'acc');
    expect(session.isNewUser, true);
    expect(session.user.id, 'u1');
  });

  test('an error envelope becomes a ServerException with the detail', () async {
    networking.response = const ErrorResponse(
      errorMessage: 'Unauthorized',
      errorCode: '401',
      data: null,
      rawData: {
        'success': false,
        'error': {'code': 'unauthorized', 'message': 'Invalid or expired OTP'},
      },
    );
    expect(
      () => dataSource.verifyOtp(
        phone: '919425876738',
        code: '000000',
        ageConfirmed: true,
      ),
      throwsA(
        isA<ServerException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.detail, 'detail', 'Invalid or expired OTP'),
      ),
    );
  });
}
