import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/event_entities.dart';

abstract interface class EventsRemoteDataSource {
  Future<List<Event>> browse({String? city, double? lng, double? lat});
  Future<Event> getById(String id);
  Future<Ticket> buyTicket({required String eventId, required int quantity});
  Future<List<NearbyPerson>> nearby(String eventId);
  Future<void> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  });
  Future<void> disableNearby(String eventId);
  Future<bool> organiserStatus();
  Future<Event> createEvent({
    required String title,
    required String venue,
    required String city,
    required double lng,
    required double lat,
    required String startAtIso,
    required int priceMinor,
    required int capacity,
  });
}

class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  EventsRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  Map<String, dynamic> _m(Object? v) =>
      v is Map<String, dynamic> ? v : const {};

  dynamic _unwrap(Object? res) {
    if (res is SuccessResponse) return res.data;
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _get(
    String e, [
    Map<String, dynamic>? q,
    Map<String, dynamic>? p,
  ]) async {
    try {
      return await _net.getAPICall(
        endpoint: e,
        queryParameters: q,
        pathParameters: p,
      );
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  Future<Object?> _post(String e, Map<String, dynamic> data) async {
    try {
      return await _net.postAPICall(endpoint: e, data: data);
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  Future<Object?> _delete(String e, Map<String, dynamic> q) async {
    try {
      return await _net.deleteAPICall(endpoint: e, queryParameters: q);
    } on AppException catch (x) {
      throw ConnectionException(x.toString());
    }
  }

  Event _event(Map<String, dynamic> j) {
    final loc = _m(j['location']);
    final coords = (loc['coordinates'] as List<dynamic>? ?? const [0, 0]);
    DateTime parseDate(dynamic v) =>
        DateTime.tryParse(v?.toString() ?? '')?.toLocal() ?? DateTime(2026);
    return Event(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      city: (j['city'] ?? '').toString(),
      venue: (j['venue'] ?? '').toString(),
      lng: coords.isNotEmpty ? (coords[0] as num).toDouble() : 0,
      lat: coords.length > 1 ? (coords[1] as num).toDouble() : 0,
      startAt: parseDate(j['startAt']),
      priceMinor: (j['priceMinor'] as num? ?? 0).toInt(),
      capacity: (j['capacity'] as num? ?? 0).toInt(),
      ticketsSold: (j['ticketsSold'] as num? ?? 0).toInt(),
      photos: (j['photos'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      houseRules: (j['houseRules'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      minAge: (j['minAge'] as num? ?? 18).toInt(),
      maxAge: (j['maxAge'] as num? ?? 60).toInt(),
      nearbyEnabled: j['nearbyEnabled'] == true,
    );
  }

  @override
  Future<List<Event>> browse({String? city, double? lng, double? lat}) async {
    final data = _unwrap(
      await _get('/events', {
        if (city != null && city.isNotEmpty) 'city': city,
        'lng': ?lng,
        'lat': ?lat,
      }),
    );
    final items = data is Map<String, dynamic>
        ? (data['items'] as List<dynamic>? ?? const [])
        : const [];
    return items.whereType<Map<String, dynamic>>().map(_event).toList();
  }

  @override
  Future<Event> getById(String id) async {
    final data = _m(_unwrap(await _get('/events/{id}', null, {'id': id})));
    return _event(data);
  }

  @override
  Future<Ticket> buyTicket({
    required String eventId,
    required int quantity,
  }) async {
    final data = _m(
      _unwrap(
        await _post('/events/tickets', {
          'eventId': eventId,
          'quantity': quantity,
        }),
      ),
    );
    return Ticket(
      id: (data['_id'] ?? data['id'] ?? '').toString(),
      code: (data['code'] ?? '').toString(),
      status: (data['status'] ?? 'pending_payment').toString(),
      totalMinor: (data['totalMinor'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<List<NearbyPerson>> nearby(String eventId) async {
    final data = _unwrap(await _get('/nearby', {'eventId': eventId}));
    final list = data is List<dynamic> ? data : const [];
    return list.whereType<Map<String, dynamic>>().map((j) {
      final p = _m(j['profile']);
      final photos = (p['photos'] as List<dynamic>? ?? const []);
      return NearbyPerson(
        // No name stays empty: the page names them in the app language.
        name: (p['name'] ?? '').toString(),
        distanceMeters: (j['distanceMeters'] as num? ?? 0).toInt(),
        job: (p['job'] ?? '').toString(),
        photo: photos.isEmpty
            ? null
            : (photos.first is Map
                  ? (photos.first['url'] ?? '').toString()
                  : photos.first.toString()),
      );
    }).toList();
  }

  @override
  Future<void> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  }) async {
    await _post('/nearby/enable', {'eventId': eventId, 'lng': lng, 'lat': lat});
  }

  @override
  Future<void> disableNearby(String eventId) async {
    await _delete('/nearby', {'eventId': eventId});
  }

  @override
  Future<bool> organiserStatus() async {
    final data = _m(_unwrap(await _get('/events/organiser/me')));
    return data['active'] == true;
  }

  @override
  Future<Event> createEvent({
    required String title,
    required String venue,
    required String city,
    required double lng,
    required double lat,
    required String startAtIso,
    required int priceMinor,
    required int capacity,
  }) async {
    final data = _m(
      _unwrap(
        await _post('/events', {
          'title': title,
          'venue': venue,
          'city': city,
          'lng': lng,
          'lat': lat,
          'startAt': startAtIso,
          'priceMinor': priceMinor,
          'capacity': capacity,
        }),
      ),
    );
    return _event(data);
  }
}
