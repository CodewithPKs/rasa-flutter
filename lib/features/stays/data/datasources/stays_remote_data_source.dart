import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/stay_models.dart';

abstract interface class StaysRemoteDataSource {
  Future<List<StayCardModel>> browse(Map<String, dynamic> query);
  Future<StayDetailModel> detail(String id);
  Future<StayQuoteModel> quote(String id, Map<String, dynamic> body);
  Future<TripModel> book(String id, Map<String, dynamic> body);
  Future<List<TripModel>> trips();
  Future<TripModel> trip(String id);
  Future<TripModel> cancelTrip(String id, String reason);

  Future<HostStatusModel> hostStatus();
  Future<List<HostListingModel>> myListings();
  Future<HostListingModel> saveListing(String? id, StayDraftModel draft);
  Future<HostListingModel> publish(String id);
  Future<HostListingModel> setPaused(String id, bool paused);
  Future<HostListingModel> setBlockedDates(
    String id,
    List<NightRangeModel> ranges,
  );
  Future<List<HostBookingModel>> hostBookings();
  Future<HostBookingModel> hostAction(
    String endpoint,
    String id, [
    Map<String, dynamic>? body,
  ]);
  Future<HostEarningsModel> earnings();
  Future<HostStatusModel> setPayout(Map<String, dynamic> body);
}

class StaysRemoteDataSourceImpl implements StaysRemoteDataSource {
  StaysRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  dynamic _data(Object? response) {
    if (response is SuccessResponse) return response.data;
    if (response is ErrorResponse) throw _toServerException(response);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Map<String, dynamic> _map(Object? response) {
    final d = _data(response);
    return d is Map<String, dynamic> ? d : const {};
  }

  List<Map<String, dynamic>> _items(Object? response) {
    final d = _data(response);
    final list = d is Map<String, dynamic>
        ? (d['items'] as List<dynamic>? ?? const [])
        : (d is List<dynamic> ? d : const []);
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  Future<Object?> _get(String e, {Map<String, dynamic>? q, String? id}) =>
      _call(
        () => _net.getAPICall(
          endpoint: e,
          queryParameters: q,
          pathParameters: id == null ? null : {'id': id},
        ),
      );

  Future<Object?> _post(String e, {Object? body, String? id}) => _call(
    () => _net.postAPICall(
      endpoint: e,
      data: body ?? const <String, dynamic>{},
      pathParameters: id == null ? null : {'id': id},
    ),
  );

  Future<Object?> _put(String e, {Object? body, String? id}) => _call(
    () => _net.putAPICall(
      endpoint: e,
      data: body,
      pathParameters: id == null ? null : {'id': id},
    ),
  );

  @override
  Future<List<StayCardModel>> browse(Map<String, dynamic> query) async =>
      _items(
        await _get(Endpoints.stays, q: query),
      ).map(StayCardModel.fromJson).toList();

  @override
  Future<StayDetailModel> detail(String id) async =>
      StayDetailModel.fromJson(_map(await _get(Endpoints.stayById, id: id)));

  @override
  Future<StayQuoteModel> quote(String id, Map<String, dynamic> body) async =>
      StayQuoteModel.fromJson(
        _map(await _post(Endpoints.stayQuote, body: body, id: id)),
      );

  @override
  Future<TripModel> book(String id, Map<String, dynamic> body) async =>
      TripModel.fromJson(
        _map(await _post(Endpoints.stayBook, body: body, id: id)),
      );

  @override
  Future<List<TripModel>> trips() async => _items(
    await _get(Endpoints.stayTrips, q: {'limit': 50}),
  ).map(TripModel.fromJson).toList();

  @override
  Future<TripModel> trip(String id) async =>
      TripModel.fromJson(_map(await _get(Endpoints.stayTrip, id: id)));

  @override
  Future<TripModel> cancelTrip(String id, String reason) async =>
      TripModel.fromJson(
        _map(
          await _post(
            Endpoints.stayTripCancel,
            body: {'reason': reason},
            id: id,
          ),
        ),
      );

  @override
  Future<HostStatusModel> hostStatus() async =>
      HostStatusModel.fromJson(_map(await _get(Endpoints.hostStatus)));

  @override
  Future<List<HostListingModel>> myListings() async => _items(
    await _get(Endpoints.hostStays),
  ).map(HostListingModel.fromJson).toList();

  @override
  Future<HostListingModel> saveListing(String? id, StayDraftModel draft) async {
    final res = id == null
        ? await _post(Endpoints.hostStays, body: draft.toJson())
        : await _put(Endpoints.hostStay, body: draft.toJson(), id: id);
    return HostListingModel.fromJson(_map(res));
  }

  @override
  Future<HostListingModel> publish(String id) async =>
      HostListingModel.fromJson(
        _map(
          await _post(
            Endpoints.hostStayPublish,
            body: {'noCameras': true},
            id: id,
          ),
        ),
      );

  @override
  Future<HostListingModel> setPaused(String id, bool paused) async =>
      HostListingModel.fromJson(
        _map(
          await _post(
            paused ? Endpoints.hostStayPause : Endpoints.hostStayResume,
            id: id,
          ),
        ),
      );

  @override
  Future<HostListingModel> setBlockedDates(
    String id,
    List<NightRangeModel> ranges,
  ) async => HostListingModel.fromJson(
    _map(
      await _put(
        Endpoints.hostStayBlocked,
        body: {'ranges': ranges.map((r) => r.toJson()).toList()},
        id: id,
      ),
    ),
  );

  @override
  Future<List<HostBookingModel>> hostBookings() async => _items(
    await _get(Endpoints.hostBookings, q: {'limit': 50}),
  ).map(HostBookingModel.fromJson).toList();

  @override
  Future<HostBookingModel> hostAction(
    String endpoint,
    String id, [
    Map<String, dynamic>? body,
  ]) async => HostBookingModel.fromJson(
    _map(await _post(endpoint, body: body, id: id)),
  );

  @override
  Future<HostEarningsModel> earnings() async =>
      HostEarningsModel.fromJson(_map(await _get(Endpoints.hostEarnings)));

  @override
  Future<HostStatusModel> setPayout(Map<String, dynamic> body) async =>
      HostStatusModel.fromJson(
        _map(await _put(Endpoints.hostPayout, body: body)),
      );
}
