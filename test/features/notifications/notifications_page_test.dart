import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/notifications/presentation/pages/notifications_page.dart';

class _Inbox implements NotificationsRepository {
  Either<Failure, NotificationInbox> answer = const Right(
    NotificationInbox(
      items: [
        AppNotification(
          id: 'n1',
          type: 'booking_confirmed',
          title: 'Spa booking confirmed ✅',
          body: 'Swedish Massage · booking RS-1',
        ),
      ],
      unread: 1,
    ),
  );

  @override
  Future<Either<Failure, NotificationInbox>> inbox() async => answer;
  @override
  Future<Either<Failure, int>> unreadCount() async => const Right(1);
  @override
  Future<Either<Failure, int>> markRead(String? id) async => const Right(0);
}

void main() {
  late _Inbox inbox;

  setUp(() {
    inbox = _Inbox();
    sl.registerSingleton<NotificationsRepository>(inbox);
    registerNotificationsFeature();
  });
  tearDown(sl.reset);

  /// English unless [strings] is given.
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: const NotificationsPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('the inbox in Hinglish; the server’s titles stay as they are', (
    tester,
  ) async {
    final hi = AppStrings.hinglish.notifications;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text(hi.title), findsOneWidget);
    expect(find.text(hi.markAllRead), findsOneWidget);
    expect(find.text('Spa booking confirmed ✅'), findsOneWidget);
  });

  testWidgets('an empty inbox', (tester) async {
    inbox.answer = const Right(NotificationInbox());
    await pump(tester, strings: AppStrings.hinglish);
    expect(find.text('Abhi kuch naya nahi 🔔'), findsOneWidget);
  });

  testWidgets('offline: no-internet words and a retry', (tester) async {
    inbox.answer = Left(NetworkFailure());
    await pump(tester);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    expect(find.byKey(const Key('reload_button')), findsOneWidget);
  });
}
