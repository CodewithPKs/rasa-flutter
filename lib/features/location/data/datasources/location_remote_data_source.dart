import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/user_location.dart';

/// Syncs the browsing location to the account (`PATCH /users/me`).
abstract interface class LocationRemoteDataSource {
  Future<void> sync(UserLocation location);
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  LocationRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  @override
  Future<void> sync(UserLocation l) async {
    final Object? res;
    try {
      res = await _net.patchAPICall(
        endpoint: '/users/me',
        data: {'city': l.city, 'lng': l.lng, 'lat': l.lat},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
  }
}
