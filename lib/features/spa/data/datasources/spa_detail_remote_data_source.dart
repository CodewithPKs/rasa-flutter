import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/booking.dart';
import '../../domain/entities/spa_detail.dart';
import '../models/spa_model.dart';

abstract interface class SpaDetailRemoteDataSource {
  Future<SpaDetail> getDetail(String spaId);
  Future<List<SlotInfo>> availability(
    String spaId,
    String dateIso,
    String serviceId,
  );
  Future<BookingQuote> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  });
  Future<Booking> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  });
}

class SpaDetailRemoteDataSourceImpl implements SpaDetailRemoteDataSource {
  SpaDetailRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  Map<String, dynamic> _asMap(Object? v) =>
      v is Map<String, dynamic> ? v : const {};

  Future<Object?> _post(String endpoint, Map<String, dynamic> data) async {
    try {
      return await _net.postAPICall(endpoint: endpoint, data: data);
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  dynamic _unwrap(Object? res) {
    if (res is SuccessResponse) return res.data;
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<SpaDetail> getDetail(String spaId) async {
    return _parseDetail(await _detailRaw(spaId));
  }

  Future<Map<String, dynamic>> _detailRaw(String spaId) async {
    final Object? res;
    try {
      res = await _net.getAPICall(
        endpoint: '/spas/{id}',
        pathParameters: {'id': spaId},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    return _asMap(_unwrap(res));
  }

  SpaDetail _parseDetail(Map<String, dynamic> d) {
    final spa = SpaModel.fromJson(_asMap(d['spa'])).toEntity();
    final services = (d['services'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (s) => SpaService(
            id: (s['_id'] ?? s['id'] ?? '').toString(),
            name: (s['name'] ?? '').toString(),
            category: (s['category'] ?? 'other').toString(),
            durationMin: (s['durationMin'] as num? ?? 0).toInt(),
            priceMinor: (s['priceMinor'] as num? ?? 0).toInt(),
            homeVisitAvailable: s['homeVisitAvailable'] == true,
            description: (s['description'] ?? '').toString(),
          ),
        )
        .toList();
    final therapists = (d['therapists'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (t) => Therapist(
            name: (t['name'] ?? '').toString(),
            gender: (t['gender'] ?? '').toString(),
            photo: (t['photo'] ?? '').toString(),
            languages: (t['languages'] as List<dynamic>? ?? const [])
                .map((e) => e.toString())
                .toList(),
          ),
        )
        .toList();
    return SpaDetail(spa: spa, services: services, therapists: therapists);
  }

  @override
  Future<List<SlotInfo>> availability(
    String spaId,
    String dateIso,
    String serviceId,
  ) async {
    final Object? res;
    try {
      res = await _net.getAPICall(
        endpoint: '/spas/{id}/availability',
        pathParameters: {'id': spaId},
        queryParameters: {'date': dateIso, 'serviceId': serviceId},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    final data = _asMap(_unwrap(res));
    return (data['slots'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (s) => SlotInfo(
            time: (s['time'] ?? '').toString(),
            available: s['available'] == true,
          ),
        )
        .toList();
  }

  @override
  Future<BookingQuote> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  }) async {
    final data = _asMap(
      _unwrap(
        await _post('/bookings/quote', {
          'spaId': spaId,
          'serviceId': serviceId,
          'mode': mode,
        }),
      ),
    );
    final p = _asMap(data['price']);
    int n(String k) => (p[k] as num? ?? 0).toInt();
    return BookingQuote(
      serviceName: (data['serviceName'] ?? '').toString(),
      durationMin: (data['durationMin'] as num? ?? 0).toInt(),
      price: PriceBreakdown(
        base: n('base'),
        homeVisitFee: n('homeVisitFee'),
        plusDiscount: n('plusDiscount'),
        coinsUsed: n('coinsUsed'),
        taxable: n('taxable'),
        gst: n('gst'),
        total: n('total'),
        gstPercent: n('gstPercent'),
      ),
    );
  }

  @override
  Future<Booking> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  }) async {
    final data = _asMap(
      _unwrap(
        await _post('/bookings', {
          'spaId': spaId,
          'serviceId': serviceId,
          'mode': mode,
          'therapistPref': therapistPref,
          'scheduledAt': scheduledAtIso,
          if (addressLine != null && addressLine.isNotEmpty)
            'address': {'line': addressLine},
          if (specialRequests != null && specialRequests.isNotEmpty)
            'specialRequests': specialRequests,
        }),
      ),
    );
    final price = _asMap(data['price']);
    return Booking(
      id: (data['_id'] ?? data['id'] ?? '').toString(),
      code: (data['code'] ?? '').toString(),
      status: (data['status'] ?? 'pending_payment').toString(),
      totalMinor: (price['total'] as num? ?? 0).toInt(),
    );
  }
}
