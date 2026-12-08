import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/app/usage_observer.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/usage/usage_stats.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/notifications/data/datasources/device_push_source.dart';
import 'package:rasa/features/notifications/data/datasources/push_remote_data_source.dart';
import 'package:rasa/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/entities/push_message.dart';
import 'package:rasa/features/notifications/domain/repositories/push_repository.dart';
import 'package:rasa/features/notifications/presentation/push/widgets/push_listener.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_networking.dart';
import '../../helpers/fake_push.dart';

class _Phone implements DevicePushSource {
  String? address = 't1';
  final changes = StreamController<String>.broadcast();
  bool offline = false;
  int forgotten = 0;

  @override
  Future<String?> token() async => address;
  @override
  Stream<String> get tokenChanges => changes.stream;
  @override
  Stream<PushMessage> get messages => const Stream.empty();
  @override
  Future<void> forget() async {
    forgotten++;
    if (offline) throw Exception('offline');
  }
}

class _Stats implements UsageStats {
  final List<String> names = [];
  @override
  void count(String name) => names.add(name);
}

/// Notes what is opened without building the page.
class _Routes extends NavigatorObserver {
  int pushed = 0;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushed++;
}

void main() {
  group('registering', () {
    late FakeNetworking net;
    late _Phone phone;
    late PushRepositoryImpl repo;
    setUp(() {
      net = FakeNetworking()
        ..response = SuccessResponse(
          successMessage: '',
          statusCode: '200',
          rawData: const {},
          data: const {'ok': true},
        );
      phone = _Phone();
      repo = PushRepositoryImpl(
        device: phone,
        remote: PushRemoteDataSourceImpl(networking: net),
      );
    });

    test('tells the server this phone, and again when it changes', () async {
      expect((await repo.enable()).toNullable(), isTrue);
      expect(net.lastCall.endpoint, Endpoints.notificationDevices);
      expect(net.lastCall.data, {'token': 't1', 'platform': 'android'});
      phone.changes.add('t2');
      await pumpEventQueue();
      expect(net.lastCall.data, {'token': 't2', 'platform': 'android'});
    });

    test('a no from the user sends nothing', () async {
      phone.address = null;
      expect((await repo.enable()).toNullable(), isFalse);
      expect(net.calls, isEmpty);
    });

    test('after sign-out the phone is forgotten, offline too', () async {
      await repo.enable();
      phone.offline = true;
      await repo.disable();
      expect(phone.forgotten, 1);
      phone.changes.add('t3');
      await pumpEventQueue();
      expect(net.calls, hasLength(1));
    });
  });

  group('messages', () {
    late FakePushRepository push;
    late _Routes routes;
    setUp(() {
      push = FakePushRepository();
      routes = _Routes();
      sl.registerSingleton<PushRepository>(push);
      registerPushFeature();
    });
    tearDown(sl.reset);

    const note = AppNotification(
      id: 'n1',
      type: 'verification',
      title: 'You are verified',
      data: {'screen': 'verify'},
    );

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          navigatorObservers: [routes],
          home: const PushListener(child: Scaffold()),
        ),
      );
      await tester.pump();
      expect(push.enabled, 1);
      expect(routes.pushed, 1);
    }

    testWidgets('one that arrives shows with a way to open it', (tester) async {
      await pump(tester);
      push.arriving.add(const PushMessage(note, tapped: false));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('You are verified'), findsOneWidget);
      expect(find.text(AppStrings.english.notifications.open), findsOneWidget);
      expect(routes.pushed, 1);
    });

    testWidgets('a tapped one opens straight away', (tester) async {
      await pump(tester);
      push.arriving.add(const PushMessage(note, tapped: true));
      await tester.idle();
      expect(routes.pushed, 2);
      expect(find.byType(VerifyPage), findsNothing); // not built yet
    });
  });

  test('usage statistics get only the name of a step', () async {
    sl.registerSingleton<AuthRepository>(FakeAuthRepository());
    registerAuthFeature();
    final stats = _Stats();
    final before = Bloc.observer;
    Bloc.observer = UsageObserver(stats);
    addTearDown(() {
      Bloc.observer = before;
      return sl.reset();
    });
    sl<AuthBloc>().add(const AuthOtpRequested('919999999999'));
    await pumpEventQueue();
    expect(stats.names, ['otp_requested']);
  });
}
