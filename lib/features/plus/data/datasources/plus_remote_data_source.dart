import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/plus_entities.dart';

abstract interface class PlusRemoteDataSource {
  Future<List<PlusPlan>> plans();
}

class PlusRemoteDataSourceImpl implements PlusRemoteDataSource {
  PlusRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  @override
  Future<List<PlusPlan>> plans() async {
    final Object? res;
    try {
      res = await _net.getAPICall(endpoint: '/subscriptions/plans');
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) {
      final data = res.data;
      final list = data is List<dynamic> ? data : const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(
            (j) => PlusPlan(
              plan: (j['plan'] ?? '').toString(),
              priceMinor: (j['priceMinor'] as num? ?? 0).toInt(),
              days: (j['days'] as num? ?? 30).toInt(),
              label: (j['label'] ?? '').toString(),
            ),
          )
          .toList();
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }
}
