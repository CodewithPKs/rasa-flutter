import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/get_app_card.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/bookings/domain/entities/my_bookings.dart';
import 'package:rasa/features/bookings/domain/repositories/my_bookings_repository.dart';
import 'package:rasa/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dating/presentation/pages/discover_page.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/home/presentation/pages/home_tab.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/notifications/domain/repositories/push_repository.dart';
import 'package:rasa/features/notifications/presentation/pages/notifications_page.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/presentation/pages/me_tab.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/shell/presentation/pages/home_shell.dart';
import 'package:rasa/features/shell/presentation/widgets/app_nav_bar.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_dost.dart';
import '../../helpers/fake_push.dart';
import '../../helpers/fake_saved.dart';
import '../../helpers/fake_stays.dart';
import '../../helpers/preview.dart';

class _Dating implements DatingRepository {
  int feeds = 0;
  @override
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) async {
    feeds++;
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<MatchSummary>>> matches() async =>
      const Right([]);
  @override
  Future<Either<Failure, List<DatingConversation>>> conversations() async =>
      const Right([]);
  @override
  Future<Either<Failure, List<DiscoverProfile>>> likedMe() async =>
      const Right([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Me implements MyProfileRepository {
  @override
  Future<Either<Failure, MyProfile?>> mine() async => const Right(null);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Spas implements SpaRepository {
  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async => const Right([]);
}

class _Events implements EventsRepository {
  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) async => const Right([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Inbox implements NotificationsRepository {
  @override
  Future<Either<Failure, NotificationInbox>> inbox() async =>
      const Right(NotificationInbox());
  @override
  Future<Either<Failure, int>> unreadCount() async => const Right(0);
  @override
  Future<Either<Failure, int>> markRead(String? id) async => const Right(0);
}

/// Counts how often the bookings are asked for.
class _Bookings implements MyBookingsRepository {
  int loads = 0;
  @override
  Future<Either<Failure, List<SpaBookingItem>>> spaBookings() async {
    loads++;
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<TicketItem>>> tickets() async => const Right([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Bookings bookings;
  late _Dating dating;

  setUp(() {
    bookings = _Bookings();
    dating = _Dating();
    sl
      ..registerSingleton<AuthRepository>(FakeAuthRepository())
      ..registerSingleton<DatingRepository>(dating)
      ..registerSingleton<MyProfileRepository>(_Me())
      ..registerSingleton<SpaRepository>(_Spas())
      ..registerSingleton<EventsRepository>(_Events())
      ..registerSingleton<StaysRepository>(FakeStaysRepository())
      ..registerSingleton<SavedRepository>(FakeSavedRepository())
      ..registerSingleton<NotificationsRepository>(_Inbox())
      ..registerSingleton<PushRepository>(FakePushRepository())
      ..registerSingleton<MyBookingsRepository>(bookings)
      ..registerSingleton<DostRepository>(FakeDostRepository());
    registerAuthFeature();
    registerDatingFeature();
    registerProfileFeature();
    registerSpaFeature();
    registerEventsFeature();
    registerStaysFeature();
    registerSavedFeature();
    registerNotificationsFeature();
    registerPushFeature();
    registerMyBookingsFeature();
    registerDostFeature();
  });
  tearDown(sl.reset);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// The shell on a phone, or with [inBrowser] on the website in a window
  /// [width] wide.
  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
    double width = 360,
    double height = 800,
    bool inBrowser = false,
  }) async {
    usePhone(tester, width: width, height: height, ratio: inBrowser ? 1 : 2);
    await preparePreview(tester);
    final places = FakeLocationRepository();
    await tester.pumpWidget(
      WebScope(
        inBrowser: inBrowser,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<AuthBloc>()),
            BlocProvider(create: (_) => sl<SavedBloc>()),
            BlocProvider(
              create: (_) => LocationBloc(
                getSaved: GetSavedLocation(places),
                detect: DetectLocation(places),
                save: SaveLocation(places),
              ),
            ),
          ],
          child: MaterialApp(
            theme: theme ?? AppTheme.light,
            debugShowCheckedModeBanner: false,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const HomeShell(),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  const pages = {
    'explore': HomeTab,
    'discover': DiscoverPage,
    'bookings': MyBookingsPage,
    'messages': DatingChatsPage,
    'profile': MeTab,
  };

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('every tab opens on a small phone with big text ($name)', (
      tester,
    ) async {
      await pump(tester, theme: theme, textScale: 1.3);
      for (final MapEntry(key: tab, value: page) in pages.entries) {
        await tester.tap(find.byKey(Key('nav_$tab')));
        await settle(tester);
        expect(find.byType(page), findsOneWidget, reason: tab);
        expect(tester.takeException(), isNull, reason: tab);
        await shoot(tester, 'shell_${tab}_$name');
      }
    });
  }

  testWidgets('back returns to Explore before it leaves the app', (
    tester,
  ) async {
    var left = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') left++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester);
    await tester.tap(find.byKey(const Key('nav_profile')));
    await settle(tester);
    expect(find.byType(MeTab), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(MeTab), findsNothing);
    expect(find.byType(HomeTab), findsOneWidget);
    expect(left, 0);

    await tester.binding.handlePopRoute();
    expect(left, 1);
  });

  testWidgets('every visit to Bookings loads them again', (tester) async {
    await pump(tester);
    expect(bookings.loads, 0);
    for (final tab in ['bookings', 'explore', 'bookings']) {
      await tester.tap(find.byKey(Key('nav_$tab')));
      await settle(tester);
    }
    expect(bookings.loads, 2);
  });

  group('website', () {
    setUp(
      () => dotenv.loadFromString(
        envString: 'APP_DOWNLOAD_URL=https://jiifto.in/rasa/get',
      ),
    );
    tearDown(() => dotenv.loadFromString(isOptional: true));

    for (final (name, theme) in [
      ('light', AppTheme.light),
      ('dark', AppTheme.dark),
    ]) {
      testWidgets(
        'a big screen has a side bar; dating stays in the app ($name)',
        (tester) async {
          await pump(
            tester,
            theme: theme,
            width: 1440,
            height: 900,
            inBrowser: true,
          );
          expect(find.byKey(const Key('shell_sideNav')), findsOneWidget);
          expect(find.byType(AppNavBar), findsNothing);
          expect(find.byType(GetAppCard), findsOneWidget);
          expect(find.text(AppStrings.english.web.appName), findsOneWidget);
          for (final MapEntry(key: tab, value: page) in pages.entries) {
            await tester.tap(find.byKey(Key('nav_$tab')));
            await settle(tester);
            expect(find.byType(page), findsOneWidget, reason: tab);
            expect(tester.takeException(), isNull, reason: tab);
            if (tab == 'discover') {
              expect(find.byKey(const Key('appOnly_dating')), findsOneWidget);
            }
            if (tab == 'messages') {
              expect(find.byKey(const Key('appOnly_chats')), findsOneWidget);
            }
            await shoot(tester, 'web_shell_${tab}_$name');
          }
          // The website never asks for people to swipe.
          expect(dating.feeds, 0);
        },
      );
    }

    testWidgets('pages open in the column; Back and the side bar close them', (
      tester,
    ) async {
      var left = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') left++;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, width: 1280, inBrowser: true);

      await tester.tap(find.byKey(const Key('home_bell')));
      await settle(tester);
      expect(find.byType(NotificationsPage), findsOneWidget);
      expect(find.byKey(const Key('shell_sideNav')), findsOneWidget);
      expect(
        tester.getSize(find.byType(NotificationsPage)).width,
        AppLayout.column,
      );
      await shoot(tester, 'web_shell_page_open');

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(NotificationsPage), findsNothing);
      expect(find.byType(HomeTab), findsOneWidget);
      expect(left, 0);

      await tester.tap(find.byKey(const Key('home_bell')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('nav_profile')));
      await settle(tester);
      expect(find.byType(NotificationsPage), findsNothing);
      expect(find.byType(MeTab), findsOneWidget);

      // Back goes to Explore, then leaves.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(HomeTab), findsOneWidget);
      expect(left, 0);
      await tester.binding.handlePopRoute();
      expect(left, 1);
    });

    testWidgets(
      'the side bar narrows, and offers the app when the card is gone',
      (tester) async {
        final web = AppStrings.english.web;
        await pump(tester, width: 900, inBrowser: true);
        expect(find.byKey(const Key('shell_sideNav')), findsOneWidget);
        expect(find.text(web.appName), findsNothing);
        expect(find.byType(GetAppCard), findsNothing);
        await shoot(tester, 'web_shell_900');

        await pump(tester, width: 1200, inBrowser: true);
        expect(find.text(web.appName), findsOneWidget);
        expect(find.byType(GetAppCard), findsNothing);
        await tester.tap(find.byKey(const Key('nav_getApp')));
        await settle(tester);
        expect(find.text(web.cardTitle), findsOneWidget);
        expect(find.byKey(const Key('getApp_qr')), findsOneWidget);
      },
    );

    testWidgets('a narrow browser keeps the bottom bar', (tester) async {
      await pump(tester, width: 400, height: 860, inBrowser: true);
      expect(find.byType(AppNavBar), findsOneWidget);
      expect(find.byKey(const Key('shell_sideNav')), findsNothing);
      await tester.tap(find.byKey(const Key('nav_discover')));
      await settle(tester);
      expect(find.byKey(const Key('appOnly_dating')), findsOneWidget);
      await shoot(tester, 'web_shell_phone_discover');
    });
  });
}
