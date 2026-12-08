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
import 'package:rasa/features/notifications/presentation/utils/notification_days.dart';
import 'package:rasa/features/notifications/presentation/widgets/notification_bell.dart';

import '../../helpers/preview.dart';

class _Inbox implements NotificationsRepository {
  int unread = 1;
  int loads = 0;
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
  Future<Either<Failure, NotificationInbox>> inbox() async {
    loads++;
    return answer;
  }

  @override
  Future<Either<Failure, int>> unreadCount() async => Right(unread);
  @override
  Future<Either<Failure, int>> markRead(String? id) async => const Right(0);
}

NotificationInbox _week() {
  final now = DateTime.now();
  final noon = DateTime(now.year, now.month, now.day, 12);
  AppNotification n(
    String id,
    String screen,
    String title,
    String body,
    DateTime at, {
    bool read = true,
  }) => AppNotification(
    id: id,
    type: '',
    title: title,
    body: body,
    data: {'screen': screen},
    createdAt: at,
    read: read,
  );
  return NotificationInbox(
    unread: 2,
    items: [
      n(
        'a',
        'chat',
        'You have a new match',
        'Say hello to Riya.',
        noon,
        read: false,
      ),
      n(
        'b',
        'booking',
        'Your spa visit is confirmed',
        'Swedish massage at Opal Spa, Saturday at 4:30 PM. Booking RS-12345.',
        noon.subtract(const Duration(hours: 2)),
        read: false,
      ),
      n(
        'c',
        'verify',
        'Your selfie is verified',
        '',
        DateTime(now.year, now.month, now.day - 1, 18, 5),
      ),
      n(
        'd',
        'trip',
        'Your stay starts tomorrow',
        'Check-in from 1 PM.',
        DateTime(now.year, now.month, now.day - 1, 9),
      ),
      n(
        'e',
        'event',
        'Ticket confirmed',
        'Open mic night',
        DateTime(now.year, now.month, now.day - 6, 20),
      ),
    ],
  );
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
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    ThemeData? theme,
    double textScale = 1,
    Widget home = const NotificationsPage(),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: AppStringsScope(
            strings: strings ?? AppStrings.english,
            child: child!,
          ),
        ),
        home: home,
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
    expect(find.text('Abhi kuch naya nahi'), findsOneWidget);
  });

  testWidgets('offline: no-internet words and a retry', (tester) async {
    inbox.answer = Left(NetworkFailure());
    await pump(tester);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    expect(find.byKey(const Key('reload_button')), findsOneWidget);
  });

  testWidgets('a failed pull to refresh keeps the list and says so', (
    tester,
  ) async {
    await pump(tester);
    inbox.answer = Left(NetworkFailure());

    await tester.fling(
      find.text('Spa booking confirmed ✅'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(inbox.loads, 2);
    expect(find.text('Spa booking confirmed ✅'), findsOneWidget);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
  });

  testWidgets('mark all read clears the bar', (tester) async {
    await pump(tester);
    final words = AppStrings.english.notifications;
    expect(find.text(words.unread(1)), findsOneWidget);
    await tester.tap(find.byKey(const Key('notifications_readAll')));
    await tester.pumpAndSettle();
    expect(find.text(words.unread(1)), findsNothing);
    expect(find.byKey(const Key('notifications_readAll')), findsNothing);
  });

  for (final (mode, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('grouped by day, in $mode, at 360 px with large text', (
      tester,
    ) async {
      inbox.answer = Right(_week());
      final words = AppStrings.english.notifications;
      usePhone(tester);
      await preparePreview(tester);
      await pump(tester, theme: theme);
      expect(find.text(words.today), findsOneWidget);
      expect(find.text(words.yesterday), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await shoot(tester, 'notifications_$mode');

      usePhone(tester, width: 360, height: 740);
      await pump(
        tester,
        theme: theme,
        textScale: 1.3,
        strings: AppStrings.hinglish,
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await shoot(tester, 'notifications_small_$mode');
    });

    testWidgets('the bell in $mode: 48 px, a badge, a tooltip that counts', (
      tester,
    ) async {
      inbox.unread = 12;
      usePhone(tester, height: 120);
      await preparePreview(tester);
      await pump(
        tester,
        theme: theme,
        home: const Scaffold(body: Center(child: NotificationBell())),
      );
      expect(find.text('9+'), findsOneWidget);
      expect(
        find.byTooltip(AppStrings.english.notifications.bell(12)),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byKey(const Key('home_bell'))),
        const Size(48, 48),
      );
      await shoot(tester, 'notifications_bell_$mode');
    });
  }

  group('notificationDays', () {
    AppNotification at(String id, DateTime? when) =>
        AppNotification(id: id, type: '', title: '', createdAt: when);

    test('splits where the day changes and keeps the order', () {
      final days = notificationDays([
        at('a', DateTime(2026, 3, 2, 23)),
        at('b', DateTime(2026, 3, 2, 1)),
        at('c', DateTime(2026, 3, 1, 23)),
        at('d', null),
      ]);
      expect(
        [for (final d in days) d.day],
        [DateTime(2026, 3, 2), DateTime(2026, 3), null],
      );
      expect([for (final n in days.first.items) n.id], ['a', 'b']);
    });

    test('names today, yesterday (over a month end) and older days', () {
      final words = AppStrings.english.notifications;
      final now = DateTime(2026, 3, 1, 9);
      String title(DateTime d) => notificationDayTitle(d, words, now: now);
      expect(title(DateTime(2026, 3)), words.today);
      expect(title(DateTime(2026, 2, 28)), words.yesterday);
      expect(title(DateTime(2026, 2, 23)), 'Monday, 23 February');
      expect(title(DateTime(2025, 12, 31)), '31 December 2025');
    });
  });
}
