import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/my_bookings_models.dart';

abstract interface class MyBookingsRemoteDataSource {
  Future<List<SpaBookingItemModel>> spaBookings();
  Future<SpaBookingItemModel> cancelSpaBooking(String id, String reason);
  Future<List<TicketItemModel>> tickets();
}

class MyBookingsRemoteDataSourceImpl implements MyBookingsRemoteDataSource {
  MyBookingsRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  dynamic _data(Object? res) {
    if (res is SuccessResponse) return res.data;
    if (res is ErrorResponse) throw _toServerException(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  List<Map<String, dynamic>> _items(Object? res) {
    final d = _data(res);
    final list = d is Map<String, dynamic>
        ? (d['items'] as List<dynamic>? ?? const [])
        : const [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  @override
  Future<List<SpaBookingItemModel>> spaBookings() async => _items(
    await _call(
      () => _net.getAPICall(
        endpoint: Endpoints.bookings,
        queryParameters: {'limit': 50},
      ),
    ),
  ).map(SpaBookingItemModel.fromJson).toList();

  @override
  Future<SpaBookingItemModel> cancelSpaBooking(String id, String reason) async {
    final d = _data(
      await _call(
        () => _net.postAPICall(
          endpoint: Endpoints.bookingCancel,
          data: {if (reason.isNotEmpty) 'reason': reason},
          pathParameters: {'id': id},
        ),
      ),
    );
    return SpaBookingItemModel.fromJson(
      d is Map<String, dynamic> ? d : const {},
    );
  }

  @override
  Future<List<TicketItemModel>> tickets() async => _items(
    await _call(
      () => _net.getAPICall(
        endpoint: Endpoints.myTickets,
        queryParameters: {'limit': 50},
      ),
    ),
  ).map(TicketItemModel.fromJson).toList();
}
