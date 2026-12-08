import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/bookings/data/models/my_bookings_models.dart';
import 'package:rasa/features/bookings/domain/entities/my_bookings.dart';
import 'package:rasa/features/bookings/domain/repositories/my_bookings_repository.dart';
import 'package:rasa/features/bookings/domain/usecases/my_bookings_usecases.dart';
import 'package:rasa/features/bookings/presentation/bloc/my_bookings_bloc.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/notifications/data/models/app_notification_model.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:rasa/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:rasa/features/notifications/presentation/pages/notifications_page.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';
import '../helpers/fake_reviews.dart';
import '../helpers/preview.dart';

class _FakeInbox implements NotificationsRepository {
  final items = <AppNotification>[
    const AppNotification(
      id: 'n1',
      type: 'booking_confirmed',
      title: 'New booking 🎉',
      body: 'Sunny room · 2030-01-10 → 2030-01-12',
      data: {'screen': 'host'},
    ),
    const AppNotification(
      id: 'n2',
      type: 'safety',
      title: 'Your selfie is verified ✅',
      read: true,
    ),
  ];
  int get _unread => items.where((n) => !n.read).length;

  @override
  Future<Either<Failure, NotificationInbox>> inbox() async =>
      Right(NotificationInbox(items: items, unread: _unread));

  @override
  Future<Either<Failure, int>> unreadCount() async => Right(_unread);

  @override
  Future<Either<Failure, int>> markRead(String? id) async {
    for (var i = 0; i < items.length; i++) {
      final n = items[i];
      if (id == null || n.id == id) {
        items[i] = AppNotification(
          id: n.id,
          type: n.type,
          title: n.title,
          body: n.body,
          data: n.data,
          read: true,
        );
      }
    }
    return Right(_unread);
  }
}

final _spa = SpaBookingItem(
  id: 'sb1',
  code: 'RS-12345',
  status: 'confirmed',
  serviceName: 'Swedish Massage',
  scheduledAt: DateTime.now().add(const Duration(days: 2)),
  totalMinor: 131900,
  spaName: 'Opal Spa',
  spaPlace: 'Arera Colony, Bhopal',
  freeCancelUntil: DateTime.now().add(const Duration(days: 1)),
);

/// A finished visit that can be rated; added by the test that needs it.
var _extraSpa = <SpaBookingItem>[];
final _past = SpaBookingItem(
  id: 'sb2',
  code: 'RS-54321',
  status: 'completed',
  serviceName: 'Thai Massage',
  scheduledAt: DateTime.now().subtract(const Duration(days: 1)),
  totalMinor: 99900,
  spaName: 'Opal Spa',
  canReview: true,
);

class _FakeBookings implements MyBookingsRepository {
  @override
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() async =>
      Right([_spa, ..._extraSpa]);

  @override
  Future<Either<Failure, SpaBookingItem>> cancelSpaBooking(
    String id,
    String reason,
  ) async => Right(
    SpaBookingItem(
      id: _spa.id,
      code: _spa.code,
      status: 'cancelled',
      serviceName: _spa.serviceName,
      scheduledAt: _spa.scheduledAt,
      totalMinor: _spa.totalMinor,
      refundMinor: _spa.totalMinor,
      spaName: _spa.spaName,
    ),
  );

  @override
  Future<Either<Failure, List<TicketItem>>> tickets() async => Right([
    TicketItem(
      id: 'tk1',
      code: 'EV-1',
      status: 'confirmed',
      eventTitle: 'Garba night',
      startAt: DateTime.now().add(const Duration(days: 3)),
      venue: 'Lal Parade Ground',
    ),
  ]);
}

void main() {
  test('a notification round-trips and knows where it goes', () {
    final n = AppNotificationModel.fromJson(const {
      '_id': 'n9',
      'type': 'booking_confirmed',
      'title': 'Your stay is confirmed ✅',
      'body': 'x',
      'data': {'screen': 'trip', 'id': 't1'},
      'readAt': null,
      'createdAt': '2030-01-01T10:00:00.000Z',
    }).toEntity();
    expect(n.screen, 'trip');
    expect(n.targetId, 't1');
    expect(n.read, isFalse);
    expect(targetFor(n), isNotNull);
    expect(AppNotificationModel.fromEntity(n).toJson()['data'], n.data);
  });

  test('spa bookings and tickets round-trip', () {
    final again = SpaBookingItemModel.fromJson(
      SpaBookingItemModel(_spa).toJson(),
    ).toEntity();
    expect(again.spaName, 'Opal Spa');
    expect(again.spaPlace, 'Arera Colony, Bhopal');
    expect(again.canCancel, isTrue);
    final t = TicketItemModel.fromJson(const {
      '_id': 'tk',
      'code': 'EV-9',
      'status': 'confirmed',
      'event': {'id': 'e1', 'title': 'Open mic', 'venue': 'Cafe'},
    }).toEntity();
    expect(t.eventTitle, 'Open mic');
  });

  test('reading one lowers the badge; mark-all clears it', () async {
    final repo = _FakeInbox();
    final bloc = NotificationsBloc(
      getInbox: GetInbox(repo),
      getUnread: GetUnreadCount(repo),
      markRead: MarkNotificationsRead(repo),
    )..add(const NotificationsOpened());
    final s = await bloc.stream.firstWhere(
      (s) => s.status == NotificationsStatus.ready,
    );
    expect(s.unread, 1);
    bloc.add(const NotificationRead('n1'));
    final after = await bloc.stream.firstWhere((s) => s.unread == 0);
    expect(after.items.first.read, isTrue);
    await bloc.close();
  });

  test('cancelling a spa booking in time says the refund', () async {
    final bloc = MyBookingsBloc(
      getSpaBookings: GetSpaBookings(_FakeBookings()),
      getTickets: GetMyTickets(_FakeBookings()),
      cancelSpaBooking: CancelSpaBooking(_FakeBookings()),
    )..add(const MyBookingsOpened());
    await bloc.stream.firstWhere((s) => s.status == MyBookingsStatus.ready);
    bloc.add(const SpaBookingCancelPressed('sb1'));
    final s = await bloc.stream.firstWhere((s) => s.tick == 1);
    expect(s.notice, MyBookingsNotice.cancelled);
    expect(s.refundMinor, 131900);
    expect(s.spa.single.status, 'cancelled');
    await bloc.close();
  });

  group('pages', () {
    setUp(() {
      sl
        ..registerSingleton<NotificationsRepository>(_FakeInbox())
        ..registerSingleton<MyBookingsRepository>(_FakeBookings());
      registerNotificationsFeature();
      registerMyBookingsFeature();
      sl.registerSingleton<ReviewsRepository>(FakeReviewsRepository());
      registerReviewsFeature();
    });
    tearDown(sl.reset);

    testWidgets('the inbox lists notifications with mark-all', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const NotificationsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(find.text('New booking 🎉'), findsOneWidget);
      expect(find.byKey(const Key('notifications_readAll')), findsOneWidget);
    });

    testWidgets('my bookings shows spa visits, tickets and the way to stays', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const MyBookingsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('bookings_trips')), findsOneWidget);
      expect(find.text('Swedish Massage'), findsOneWidget);
      expect(find.byKey(const Key('spaBooking_cancel_sb1')), findsOneWidget);
      expect(find.text('Garba night'), findsOneWidget);
    });

    testWidgets('a finished visit can be rated from my bookings', (
      tester,
    ) async {
      _extraSpa = [_past];
      addTearDown(() => _extraSpa = []);
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const MyBookingsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('spaBooking_rate_sb1')), findsNothing);
      await tester.ensureVisible(
        find.byKey(const Key('spaBooking_rate_sb2'), skipOffstage: false),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('spaBooking_rate_sb2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rate_star_4')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('rate_submit')));
      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text(AppStrings.english.bookings.thanksForRating),
        findsOneWidget,
      );
    });
  });
}
