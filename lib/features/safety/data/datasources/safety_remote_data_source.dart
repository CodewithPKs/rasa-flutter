import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';
import 'package:rasa/features/location/data/datasources/device_location_source.dart';

import '../models/safety_models.dart';

abstract interface class SafetyRemoteDataSource {
  Future<void> report(Map<String, dynamic> body);
  Future<void> block(String userId);
  Future<void> unblock(String userId);
  Future<List<BlockedUserModel>> blocked();
  Future<List<TrustedContactModel>> trustedContacts();
  Future<List<TrustedContactModel>> saveTrustedContacts(
    List<TrustedContactModel> contacts,
  );
  Future<SosReceiptModel> raiseSos(Map<String, dynamic> body);

  /// The phone's GPS; null when it can't be had quickly (SOS never waits on it).
  Future<({double lat, double lng})?> currentPosition();
}

class SafetyRemoteDataSourceImpl implements SafetyRemoteDataSource {
  SafetyRemoteDataSourceImpl({
    required Networking networking,
    required DeviceLocationSource location,
  }) : _net = networking,
       _location = location;

  final Networking _net;
  final DeviceLocationSource _location;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  Object? _body(Object? response) {
    if (response is SuccessResponse) return response.rawData;
    if (response is ErrorResponse) throw _toServerException(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Map<String, dynamic> _data(Object? response) {
    final raw = _body(response);
    final data = raw is Map<String, dynamic> ? raw['data'] : null;
    return data is Map<String, dynamic> ? data : const {};
  }

  List<dynamic> _list(Object? response) {
    final raw = _body(response);
    final data = raw is Map<String, dynamic> ? raw['data'] : null;
    return data is List<dynamic> ? data : const [];
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  @override
  Future<void> report(Map<String, dynamic> body) async {
    _body(
      await _call(
        () => _net.postAPICall(endpoint: Endpoints.safetyReports, data: body),
      ),
    );
  }

  @override
  Future<void> block(String userId) async {
    _body(
      await _call(
        () => _net.postAPICall(
          endpoint: Endpoints.safetyBlocks,
          data: {'userId': userId},
        ),
      ),
    );
  }

  @override
  Future<void> unblock(String userId) async {
    _body(
      await _call(
        () => _net.deleteAPICall(
          endpoint: Endpoints.safetyBlock,
          pathParameters: {'userId': userId},
        ),
      ),
    );
  }

  @override
  Future<List<BlockedUserModel>> blocked() async {
    final list = _list(
      await _call(() => _net.getAPICall(endpoint: Endpoints.safetyBlocks)),
    );
    return list
        .whereType<Map<String, dynamic>>()
        .map(BlockedUserModel.fromJson)
        .toList();
  }

  List<TrustedContactModel> _contacts(Map<String, dynamic> data) =>
      (data['contacts'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TrustedContactModel.fromJson)
          .toList();

  @override
  Future<List<TrustedContactModel>> trustedContacts() async => _contacts(
    _data(
      await _call(
        () => _net.getAPICall(endpoint: Endpoints.safetyTrustedContacts),
      ),
    ),
  );

  @override
  Future<List<TrustedContactModel>> saveTrustedContacts(
    List<TrustedContactModel> contacts,
  ) async => _contacts(
    _data(
      await _call(
        () => _net.putAPICall(
          endpoint: Endpoints.safetyTrustedContacts,
          data: {'contacts': contacts.map((c) => c.toJson()).toList()},
        ),
      ),
    ),
  );

  @override
  Future<SosReceiptModel> raiseSos(Map<String, dynamic> body) async =>
      SosReceiptModel.fromJson(
        _data(
          await _call(
            () => _net.postAPICall(endpoint: Endpoints.safetySos, data: body),
          ),
        ),
      );

  @override
  Future<({double lat, double lng})?> currentPosition() async {
    try {
      return await _location.current().timeout(const Duration(seconds: 10));
    } catch (_) {
      return null;
    }
  }
}
