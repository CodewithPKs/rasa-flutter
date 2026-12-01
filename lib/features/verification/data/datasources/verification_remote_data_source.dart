import 'package:dio/dio.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/verification_models.dart';

abstract interface class VerificationRemoteDataSource {
  Future<VerificationModel> status();
  Future<SelfieChallengeModel> challenge();
  Future<VerificationModel> submitSelfie(String challengeId, String filePath);
  Future<VerificationModel> submitId(
    String docType,
    String last4,
    String filePath,
  );
}

class VerificationRemoteDataSourceImpl implements VerificationRemoteDataSource {
  VerificationRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  Map<String, dynamic> _data(Object? response) {
    if (response is SuccessResponse) {
      final d = response.data;
      return d is Map<String, dynamic> ? d : const {};
    }
    if (response is ErrorResponse) throw _toServerException(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  @override
  Future<VerificationModel> status() async => VerificationModel.fromJson(
    _data(
      await _call(() => _net.getAPICall(endpoint: Endpoints.verificationMe)),
    ),
  );

  @override
  Future<SelfieChallengeModel> challenge() async =>
      SelfieChallengeModel.fromJson(
        _data(
          await _call(
            () => _net.postAPICall(
              endpoint: Endpoints.verificationChallenge,
              data: const <String, dynamic>{},
            ),
          ),
        ),
      );

  @override
  Future<VerificationModel> submitSelfie(
    String challengeId,
    String filePath,
  ) async {
    final form = FormData.fromMap({
      'challengeId': challengeId,
      'file': await MultipartFile.fromFile(filePath, filename: 'selfie.jpg'),
    });
    return VerificationModel.fromJson(
      _data(
        await _call(
          () => _net.postAPICall(
            endpoint: Endpoints.verificationSelfie,
            data: form,
          ),
        ),
      ),
    );
  }

  @override
  Future<VerificationModel> submitId(
    String docType,
    String last4,
    String filePath,
  ) async {
    final name = filePath.toLowerCase().endsWith('.pdf') ? 'id.pdf' : 'id.jpg';
    final form = FormData.fromMap({
      'docType': docType,
      'last4': last4,
      'file': await MultipartFile.fromFile(filePath, filename: name),
    });
    return VerificationModel.fromJson(
      _data(
        await _call(
          () =>
              _net.postAPICall(endpoint: Endpoints.verificationId, data: form),
        ),
      ),
    );
  }
}
