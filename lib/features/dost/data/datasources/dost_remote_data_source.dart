import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/dost_models.dart';

abstract interface class DostRemoteDataSource {
  Future<DostStatusModel> status();
  Future<DostReplyModel> chat(Map<String, dynamic> body);
  Future<void> report(Map<String, dynamic> body);
}

class DostRemoteDataSourceImpl implements DostRemoteDataSource {
  DostRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  Map<String, dynamic> _map(Object? response) {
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
  Future<DostStatusModel> status() async => DostStatusModel.fromJson(
    _map(await _call(() => _net.getAPICall(endpoint: Endpoints.dost))),
  );

  @override
  Future<DostReplyModel> chat(Map<String, dynamic> body) async =>
      DostReplyModel.fromJson(
        _map(
          await _call(
            () => _net.postAPICall(endpoint: Endpoints.dostChat, data: body),
          ),
        ),
      );

  @override
  Future<void> report(Map<String, dynamic> body) async {
    _map(
      await _call(
        () => _net.postAPICall(endpoint: Endpoints.dostReport, data: body),
      ),
    );
  }
}
