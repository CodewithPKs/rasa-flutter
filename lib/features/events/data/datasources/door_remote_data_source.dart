import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/door_entities.dart';

abstract interface class DoorRemoteDataSource {
  Future<List<HostedEvent>> hostedEvents();
  Future<Admission> checkIn({required String eventId, required String code});
}

class DoorRemoteDataSourceImpl implements DoorRemoteDataSource {
  DoorRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  Future<T> _data<T>(Future<Object?> Function() run) async {
    final Object? res;
    try {
      res = await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    if (res is SuccessResponse && res.data is T) return res.data as T;
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  static DateTime? _date(Object? v) =>
      DateTime.tryParse('${v ?? ''}')?.toLocal();

  static int _int(Object? v) => v is num ? v.toInt() : 0;

  @override
  Future<List<HostedEvent>> hostedEvents() async {
    final list = await _data<List<dynamic>>(
      () => _net.getAPICall(endpoint: Endpoints.hostedEvents),
    );
    return [
      for (final j in list.whereType<Map<String, dynamic>>())
        if (_date(j['startAt']) case final startAt?)
          HostedEvent(
            id: '${j['id'] ?? ''}',
            title: '${j['title'] ?? ''}',
            startAt: startAt,
            endAt: _date(j['endAt']),
            venue: '${j['venue'] ?? ''}',
            city: '${j['city'] ?? ''}',
            sold: _int(j['sold']),
            checkedIn: _int(j['checkedIn']),
          ),
    ];
  }

  @override
  Future<Admission> checkIn({
    required String eventId,
    required String code,
  }) async {
    final j = await _data<Map<String, dynamic>>(
      () => _net.postAPICall(
        endpoint: Endpoints.eventCheckIn,
        pathParameters: {'id': eventId},
        data: {'code': code},
      ),
    );
    return Admission(
      holderName: '${j['holderName'] ?? ''}',
      quantity: _int(j['quantity']),
      sold: _int(j['sold']),
      checkedIn: _int(j['checkedIn']),
    );
  }
}
