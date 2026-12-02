import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/contact_book.dart';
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

  /// The dating profile's privacy switches; null when there's no profile yet.
  Future<Map<String, dynamic>?> profilePrivacy();
  Future<Map<String, dynamic>> savePrivacy(Map<String, dynamic> body);
  Future<int> hiddenContacts();

  /// Sends these numbers to hide from; an empty list clears them.
  Future<int> setHiddenContacts(List<String> phones);

  /// The address book's numbers; null when the person declined access.
  Future<List<String>?> deviceContactNumbers();
}

class SafetyRemoteDataSourceImpl implements SafetyRemoteDataSource {
  SafetyRemoteDataSourceImpl({
    required Networking networking,
    required DeviceLocationSource location,
    required ContactBook contacts,
  }) : _net = networking,
       _location = location,
       _contactBook = contacts;

  final Networking _net;
  final DeviceLocationSource _location;
  final ContactBook _contactBook;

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

  @override
  Future<Map<String, dynamic>?> profilePrivacy() async {
    final res = await _call(
      () => _net.getAPICall(endpoint: Endpoints.myProfile),
    );
    if (res is ErrorResponse && res.errorCode == '404') return null;
    return _data(res);
  }

  @override
  Future<Map<String, dynamic>> savePrivacy(Map<String, dynamic> body) async =>
      _data(
        await _call(
          () => _net.patchAPICall(
            endpoint: Endpoints.myProfilePreferences,
            data: body,
          ),
        ),
      );

  int _count(Map<String, dynamic> d) => (d['count'] as num? ?? 0).toInt();

  @override
  Future<int> hiddenContacts() async => _count(
    _data(
      await _call(
        () => _net.getAPICall(endpoint: Endpoints.safetyHiddenContacts),
      ),
    ),
  );

  @override
  Future<int> setHiddenContacts(List<String> phones) async => _count(
    _data(
      phones.isEmpty
          ? await _call(
              () =>
                  _net.deleteAPICall(endpoint: Endpoints.safetyHiddenContacts),
            )
          : await _call(
              () => _net.putAPICall(
                endpoint: Endpoints.safetyHiddenContacts,
                data: {'phones': phones},
              ),
            ),
    ),
  );

  @override
  Future<List<String>?> deviceContactNumbers() => _contactBook.phoneNumbers();
}
