// The server sends to FCM tokens, which the plugin is replacing with
// installation ids; moving over means changing both sides at once.
// ignore_for_file: deprecated_member_use
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rasa/core/services/firebase/firebase_setup.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_message.dart';

/// The phone's side of push.
abstract interface class DevicePushSource {
  /// Asks for permission; this phone's push address, or null without one.
  Future<String?> token();
  Stream<String> get tokenChanges;
  Stream<PushMessage> get messages;
  Future<void> forget();
}

/// Firebase Cloud Messaging; does nothing while Firebase is off.
class FirebasePushSource implements DevicePushSource {
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<String?> token() async {
    if (!firebaseOn) return null;
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      return null;
    }
    return _fcm.getToken();
  }

  @override
  Stream<String> get tokenChanges =>
      firebaseOn ? _fcm.onTokenRefresh : const Stream.empty();

  @override
  Stream<PushMessage> get messages async* {
    if (!firebaseOn) return;
    final first = await _fcm.getInitialMessage();
    if (first != null) yield _message(first, tapped: true);
    yield* _live;
  }

  Stream<PushMessage> get _live => Stream.multi((out) {
    final open = FirebaseMessaging.onMessage.listen(
      (m) => out.add(_message(m, tapped: false)),
    );
    final taps = FirebaseMessaging.onMessageOpenedApp.listen(
      (m) => out.add(_message(m, tapped: true)),
    );
    out.onCancel = () async {
      await open.cancel();
      await taps.cancel();
    };
  });

  @override
  Future<void> forget() async {
    if (firebaseOn) await _fcm.deleteToken();
  }

  static PushMessage _message(RemoteMessage m, {required bool tapped}) =>
      PushMessage(
        AppNotification(
          id: m.messageId ?? '',
          type: '${m.data['type'] ?? ''}',
          title: m.notification?.title ?? '',
          body: m.notification?.body ?? '',
          data: {for (final e in m.data.entries) e.key: '${e.value}'},
        ),
        tapped: tapped,
      );
}
