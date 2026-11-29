import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/spa_model.dart';

abstract interface class SpaRemoteDataSource {
  Future<List<SpaModel>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  });
}

class SpaRemoteDataSourceImpl implements SpaRemoteDataSource {
  SpaRemoteDataSourceImpl({required Networking networking})
    : _networking = networking;
  final Networking _networking;

  @override
  Future<List<SpaModel>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async {
    final Object? response;
    try {
      response = await _networking.getAPICall(
        endpoint: Endpoints.spas,
        queryParameters: {
          if (city != null && city.isNotEmpty) 'city': city,
          if (query != null && query.isNotEmpty) 'q': query,
          'lng': ?lng,
          'lat': ?lat,
          'limit': 50,
        },
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }

    if (response is SuccessResponse) {
      final data = response.data;
      final items = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? const [])
          : const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(SpaModel.fromJson)
          .toList();
    }
    if (response is ErrorResponse) throw serverExceptionFrom(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }
}
