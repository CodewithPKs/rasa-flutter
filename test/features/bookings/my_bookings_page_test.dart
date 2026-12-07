import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/bookings/domain/entities/my_bookings.dart';
import 'package:rasa/features/bookings/domain/repositories/my_bookings_repository.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';

final _upcoming = SpaBookingItem(
  id: 'sb1',
  code: 'RS-12345',
  status: 'confirmed',
  serviceName: 'Swedish Massage',
  scheduledAt: DateTime.now().add(const Duration(days: 2)),
  totalMinor: 131900,
  spaName: 'Opal Spa',
  atHome: true,
  freeCancelUntil: DateTime.now().add(const Duration(days: 1)),
);

final _ticket = TicketItem(
  id: 'tk1',
  code: 'EV-1',
  status: 'confirmed',
  quantity: 2,
  eventTitle: 'Garba night',
  startAt: DateTime.now().add(const Duration(days: 3)),
  venue: 'Lal Parade Ground',
);

class _FakeBookings implements MyBookingsRepository {
  /// What cancelling returns; a refunded booking unless a test sets it.
  Either<Failure, SpaBookingItem>? cancelAnswer;

  @override
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() async =>
      Right([_upcoming]);

  @override
  Future<Either<Failure, SpaBookingItem>> cancelSpaBooking(
    String id,
    String reason,
  ) async =>
      cancelAnswer ??
      Right(
        SpaBookingItem(
          id: _upcoming.id,
          code: _upcoming.code,
          status: 'cancelled',
          serviceName: _upcoming.serviceName,
          scheduledAt: _upcoming.scheduledAt,
          totalMinor: _upcoming.totalMinor,
          refundMinor: _upcoming.totalMinor,
          spaName: _upcoming.spaName,
        ),
      );

  @override
  Future<Either<Failure, List<TicketItem>>> tickets() async => Right([_ticket]);
}

void main() {
  late _FakeBookings repo;

  setUp(() {
    repo = _FakeBookings();
    sl.registerSingleton<MyBookingsRepository>(repo);
    registerMyBookingsFeature();
  });
  tearDown(sl.reset);

  /// English unless [strings] is given.
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: const MyBookingsPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> cancelAndConfirm(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('spaBooking_cancel_sb1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await tester.pumpAndSettle();
  }

  group('words', () {
    test('statuses the server stores get words; unknown ones stay', () {
      final en = AppStrings.english.bookings;
      final hi = AppStrings.hinglish.bookings;
      expect(en.status('pending_payment'), 'Awaiting payment');
      expect(hi.status('pending_payment'), 'Payment baaki hai');
      expect(en.status('no_show'), 'Missed');
      expect(hi.status('refunded'), 'Refund ho gaya');
      expect(en.status('on_hold'), 'on_hold');
      expect(hi.status('on_hold'), 'on_hold');
    });

    test('the refund line carries the amount in both languages', () {
      expect(
        AppStrings.english.bookings.cancelledWithRefund('₹1319'),
        'Cancelled. ₹1319 is on its way back.',
      );
      expect(
        AppStrings.hinglish.bookings.cancelledWithRefund('₹1319'),
        contains('₹1319'),
      );
    });
  });

  testWidgets('cancelling in time says the full refund, then confirms it', (
    tester,
  ) async {
    final en = AppStrings.english.bookings;
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Swedish Massage · ${en.atHome}'), findsOneWidget);

    await tester.tap(find.byKey(const Key('spaBooking_cancel_sb1')));
    await tester.pumpAndSettle();
    expect(find.text(en.cancelQuestion), findsOneWidget);
    expect(find.text(en.cancelFullRefund), findsOneWidget);
    expect(find.text(en.yesCancel), findsOneWidget);

    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await tester.pumpAndSettle();
    expect(find.text(en.cancelledWithRefund('₹1319')), findsOneWidget);
  });

  testWidgets('a failed cancel shows the server’s words as they are', (
    tester,
  ) async {
    repo.cancelAnswer = Left(
      ServerFailure(errorCode: 'TOO_LATE', message: 'Slot already started'),
    );
    await pump(tester);
    await cancelAndConfirm(tester);
    expect(find.text('Slot already started'), findsOneWidget);
  });

  testWidgets('My bookings in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.bookings;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text('Meri bookings'), findsOneWidget);
    expect(find.text(hi.tabSpa), findsOneWidget);
    expect(find.text(hi.tabStays), findsOneWidget);
    expect(find.text('Swedish Massage · ghar pe'), findsOneWidget);
    expect(find.text('${hi.status('confirmed')} · ₹1,319'), findsOneWidget);
    expect(find.text(AppStrings.hinglish.common.cancel), findsOneWidget);

    // Cancelling, then the refund, in plain Hinglish.
    await tester.tap(find.byKey(const Key('spaBooking_cancel_sb1')));
    await tester.pumpAndSettle();
    expect(find.text(hi.cancelQuestion), findsOneWidget);
    expect(find.text(hi.cancelFullRefund), findsOneWidget);
    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await tester.pumpAndSettle();
    expect(find.text(hi.cancelledWithRefund('₹1319')), findsOneWidget);

    // The tickets tab.
    await tester.tap(find.text(hi.tabEvents));
    await tester.pumpAndSettle();
    expect(find.text('Garba night'), findsOneWidget);
    expect(
      find.text(
        '${hi.status('confirmed')} · ${hi.ticketCount(2)} · '
        '${hi.ticketCode('EV-1')}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('offline in Hinglish: no-internet words and a retry', (
    tester,
  ) async {
    sl.unregister<MyBookingsRepository>();
    sl.registerSingleton<MyBookingsRepository>(_Offline());
    await pump(tester, strings: AppStrings.hinglish);
    expect(find.text(AppStrings.hinglish.common.noInternet), findsOneWidget);
    expect(find.byKey(const Key('reload_button')), findsOneWidget);
  });
}

class _Offline implements MyBookingsRepository {
  @override
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() async =>
      Left(NetworkFailure());
  @override
  Future<Either<Failure, SpaBookingItem>> cancelSpaBooking(
    String id,
    String reason,
  ) async => Left(NetworkFailure());
  @override
  Future<Either<Failure, List<TicketItem>>> tickets() async =>
      Left(NetworkFailure());
}
