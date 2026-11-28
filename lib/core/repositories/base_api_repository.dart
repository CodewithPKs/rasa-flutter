import 'package:dio/dio.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';

class BaseApiRepo {
  /// One client per host. The Rasa API gets 20s connect/receive/send timeouts —
  /// generous enough for OTP + payments round-trips on a mobile network.
  final Map<ApiHost, Dio> dios = {
    ApiHost.api: Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrlMain,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
      ),
    ),
  };
}
