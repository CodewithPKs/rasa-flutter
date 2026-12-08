import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

abstract interface class PushRemoteDataSource {
  Future<void> register(String token);
}

class PushRemoteDataSourceImpl implements PushRemoteDataSource {
  PushRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  @override
  Future<void> register(String token) async {
    final Object? res;
    try {
      res = await _net.postAPICall(
        endpoint: Endpoints.notificationDevices,
        data: {'token': token, 'platform': 'android'},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
  }
}
