import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  /// Returns the dev echo code when the server runs in dev mode, else `null`.
  Future<String?> requestOtp(String phone);

  Future<AuthSessionModel> verifyOtp({
    required String phone,
    required String code,
    required bool ageConfirmed,
  });

  /// Best-effort server-side session revoke.
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required Networking networking})
    : _networking = networking;

  final Networking _networking;

  @override
  Future<String?> requestOtp(String phone) async {
    final Object? response;
    try {
      response = await _networking.postAPICall(
        endpoint: Endpoints.requestOtp,
        data: {'phone': phone},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }

    if (response is SuccessResponse) {
      final data = response.data;
      if (data is Map<String, dynamic>) return data['devCode']?.toString();
      return null;
    }
    if (response is ErrorResponse) throw serverExceptionFrom(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<AuthSessionModel> verifyOtp({
    required String phone,
    required String code,
    required bool ageConfirmed,
  }) async {
    final Object? response;
    try {
      response = await _networking.postAPICall(
        endpoint: Endpoints.verifyOtp,
        data: {'phone': phone, 'code': code, 'ageConfirmed': ageConfirmed},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }

    if (response is SuccessResponse) {
      final data = response.data;
      return AuthSessionModel.fromJson(
        data is Map<String, dynamic> ? data : const {},
      );
    }
    if (response is ErrorResponse) throw serverExceptionFrom(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<void> logout() async {
    try {
      await _networking.postAPICall(endpoint: Endpoints.logout);
    } on AppException {
      // Best effort — local sign-out proceeds regardless.
    }
  }
}
