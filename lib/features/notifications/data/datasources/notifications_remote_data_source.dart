import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../../domain/entities/app_notification.dart';
import '../models/app_notification_model.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<NotificationInbox> inbox();
  Future<int> unread();
  Future<int> markRead(String? id);
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  ServerException _toServerException(ErrorResponse r) => serverExceptionFrom(r);

  Map<String, dynamic> _data(Object? res) {
    if (res is SuccessResponse) {
      final d = res.data;
      return d is Map<String, dynamic> ? d : const {};
    }
    if (res is ErrorResponse) throw _toServerException(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  Future<Object?> _call(Future<Object?> Function() run) async {
    try {
      return await run();
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
  }

  @override
  Future<NotificationInbox> inbox() async {
    final d = _data(
      await _call(
        () => _net.getAPICall(
          endpoint: Endpoints.notifications,
          queryParameters: {'limit': 50},
        ),
      ),
    );
    return NotificationInbox(
      items: (d['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((j) => AppNotificationModel.fromJson(j).toEntity())
          .toList(),
      unread: (d['unread'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<int> unread() async =>
      ((_data(
                    await _call(
                      () => _net.getAPICall(
                        endpoint: Endpoints.notificationsUnread,
                      ),
                    ),
                  )['unread'])
                  as num? ??
              0)
          .toInt();

  @override
  Future<int> markRead(String? id) async =>
      ((_data(
                    await _call(
                      () => id == null
                          ? _net.postAPICall(
                              endpoint: Endpoints.notificationsRead,
                              data: const <String, dynamic>{},
                            )
                          : _net.postAPICall(
                              endpoint: Endpoints.notificationRead,
                              data: const <String, dynamic>{},
                              pathParameters: {'id': id},
                            ),
                    ),
                  )['unread'])
                  as num? ??
              0)
          .toInt();
}
