import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

abstract interface class PartnerRemoteDataSource {
  Future<void> apply({
    required String businessName,
    required String contactName,
    required String phone,
  });
  Future<String> createSpa(Map<String, dynamic> body); // returns spa id
  Future<void> addService(String spaId, Map<String, dynamic> body);
  Future<void> submitSpa(String spaId);
}

class PartnerRemoteDataSourceImpl implements PartnerRemoteDataSource {
  PartnerRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  dynamic _unwrap(Object? res) {
    if (res is SuccessResponse) return res.data;
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _post(
    String e,
    Map<String, dynamic> data, [
    Map<String, dynamic>? p,
  ]) async {
    try {
      return await _net.postAPICall(endpoint: e, data: data, pathParameters: p);
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  @override
  Future<void> apply({
    required String businessName,
    required String contactName,
    required String phone,
  }) async {
    try {
      _unwrap(
        await _post('/partners/apply', {
          'businessName': businessName,
          'contactName': contactName,
          'phone': phone,
        }),
      );
    } on ServerException catch (e) {
      // Re-applying is fine — the owner already has a partner record.
      if ((e.detail ?? '').toLowerCase().contains('already applied')) return;
      rethrow;
    }
  }

  @override
  Future<String> createSpa(Map<String, dynamic> body) async {
    final data = _unwrap(await _post('/partner/spas', body));
    final m = data is Map<String, dynamic> ? data : const {};
    return (m['_id'] ?? m['id'] ?? '').toString();
  }

  @override
  Future<void> addService(String spaId, Map<String, dynamic> body) async {
    _unwrap(
      await _post('/partner/spas/{spaId}/services', body, {'spaId': spaId}),
    );
  }

  @override
  Future<void> submitSpa(String spaId) async {
    _unwrap(
      await _post('/partner/spas/{spaId}/submit', const {}, {'spaId': spaId}),
    );
  }
}
