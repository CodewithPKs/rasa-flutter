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
import 'package:rasa/core/widgets/art/page_aura.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/bookings/presentation/utils/bookings_format.dart';

import '../../helpers/preview.dart';

final _upcoming = SpaBookingItem(
  id: 'sb1',
  code: 'RS-12345',
  status: 'confirmed',
  serviceName: 'Swedish Massage',
  scheduledAt: DateTime.now().add(const Duration(days: 2)),
  totalMinor: 131900,
  spaName: 'Opal Spa',
  spaPlace: 'Arera Colony, Bhopal',
  spaPhoto: 'https://cdn.example.com/a.jpg',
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

/// Finished, rated.
final _past = SpaBookingItem(
  id: 'sb0',
  code: 'RS-1',
  status: 'completed',
  serviceName: 'Thai Massage',
  scheduledAt: DateTime.now().subtract(const Duration(days: 9)),
  totalMinor: 99900,
  spaName: 'Opal Spa',
  reviewed: true,
);

/// Called off although its day is still to come.
final _cancelled = SpaBookingItem(
  id: 'sb3',
  code: 'RS-3',
  status: 'cancelled',
  serviceName: 'Classic Facial',
  scheduledAt: DateTime.now().add(const Duration(days: 5)),
  totalMinor: 119900,
  refundMinor: 119900,
  spaName: 'The Banyan House Spa & Wellness',
  spaPhoto: 'https://cdn.example.com/b.jpg',
);

class _FakeBookings implements MyBookingsRepository {
  /// What cancelling returns; a refunded booking unless a test sets it.
  Either<Failure, SpaBookingItem>? cancelAnswer;

  List<SpaBookingItem> spa = [_upcoming];
  List<TicketItem> events = [_ticket];

  @override
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() async =>
      Right(spa);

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
  Future<Either<Failure, List<TicketItem>>> tickets() async => Right(events);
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
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    ThemeData? theme,
    bool showBack = true,
    double width = 390,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width);
    await preparePreview(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.dark,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: AppStringsScope(
            strings: strings ?? AppStrings.english,
            child: child!,
          ),
        ),
        // As a tab it lies on the shell's aura.
        home: showBack
            ? const MyBookingsPage()
            : const Material(
                child: Stack(
                  children: [
                    PageAura(height: 340),
                    MyBookingsPage(showBack: false),
                  ],
                ),
              ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> openCancel(WidgetTester tester) async {
    final button = find.byKey(const Key('spaBooking_cancel_sb1'));
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> cancelAndConfirm(WidgetTester tester) async {
    await openCancel(tester);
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

    test('the countdown counts calendar days, and stops when it is over', () {
      final en = AppStrings.english.bookings;
      final now = DateTime(2026, 12, 1, 23, 30);
      expect(countdown(DateTime(2026, 12, 1, 8), en, now: now), 'Today');
      expect(countdown(DateTime(2026, 12, 2, 0, 5), en, now: now), 'Tomorrow');
      expect(countdown(DateTime(2026, 12, 4), en, now: now), 'In 3 days');
      expect(countdown(DateTime(2026, 11, 30), en, now: now), isNull);
      expect(countdown(null, en, now: now), isNull);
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

    await openCancel(tester);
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
    expect(find.text(hi.nextUp), findsOneWidget);
    expect(find.text(hi.stays), findsOneWidget);
    expect(find.text('Swedish Massage · ghar pe'), findsOneWidget);
    expect(find.text('${hi.status('confirmed')} · ₹1,319'), findsOneWidget);
    expect(find.text(AppStrings.hinglish.common.cancel), findsOneWidget);

    // Cancelling, then the refund, in plain Hinglish.
    await openCancel(tester);
    expect(find.text(hi.cancelQuestion), findsOneWidget);
    expect(find.text(hi.cancelFullRefund), findsOneWidget);
    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await tester.pumpAndSettle();
    expect(find.text(hi.cancelledWithRefund('₹1319')), findsOneWidget);

    // The ticket is next now.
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

  testWidgets('what is next leads; past and cancelled come last', (
    tester,
  ) async {
    final en = AppStrings.english.bookings;
    repo.spa = [_past, _cancelled, _upcoming];
    await pump(tester, showBack: false);
    double top(Finder f) => tester.getTopLeft(f).dy;
    final upNext = find.text(en.nextUp);
    expect(top(upNext), lessThan(top(find.byKey(const Key('spaBooking_sb1')))));
    expect(find.text('RS-12345'), findsOneWidget, reason: 'the code to show');
    await tester.scrollUntilVisible(
      find.byKey(const Key('spaBooking_sb0')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      top(find.text(en.past)),
      lessThan(top(find.byKey(const Key('spaBooking_sb3')))),
    );
    expect(find.text(en.youRatedThis), findsOneWidget);
  });

  testWidgets('as a tab it has no back button', (tester) async {
    await pump(tester, showBack: false);
    expect(find.byTooltip(AppStrings.english.common.back), findsNothing);
    expect(find.text(AppStrings.english.bookings.title), findsOneWidget);
  });

  testWidgets('nothing booked: says so and still leads to stays', (
    tester,
  ) async {
    repo
      ..spa = []
      ..events = [];
    await pump(tester);
    expect(find.text(AppStrings.english.bookings.emptyTitle), findsOneWidget);
    expect(find.byKey(const Key('bookings_trips')), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('it fits a small phone with large text: $name', (tester) async {
      repo.spa = [_past, _cancelled, _upcoming];
      await pump(
        tester,
        theme: theme,
        showBack: false,
        width: 360,
        textScale: 1.3,
      );
      await shoot(tester, 'bookings_$name');
      final scroll = find.byType(CustomScrollView);
      await tester.drag(scroll, const Offset(0, -640));
      await tester.pump();
      await shoot(tester, 'bookings_${name}_2');
      await tester.drag(scroll, const Offset(0, -900));
      await tester.pump();
      await shoot(tester, 'bookings_${name}_3');
      expect(tester.takeException(), isNull);
      repo
        ..spa = []
        ..events = [];
      await tester.pumpWidget(const SizedBox());
      await pump(tester, theme: theme, width: 360, textScale: 1.3);
      await shoot(tester, 'bookings_${name}_empty');
      expect(tester.takeException(), isNull);
    });
  }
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
