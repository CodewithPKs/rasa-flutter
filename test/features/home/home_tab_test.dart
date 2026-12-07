import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/home/presentation/pages/home_tab.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/notifications/domain/entities/app_notification.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/profile/domain/entities/my_profile.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';

import '../../helpers/fake_dost.dart';

void main() {
  late LocationBloc location;
  late _Events events;
  late _Spas spaRepo;

  setUp(() {
    // Dost's card stays hidden: its status fails quietly.
    final dost = FakeDostRepository()..statusFailure = NetworkFailure();
    events = _Events();
    spaRepo = _Spas();
    sl
      ..registerSingleton<DostRepository>(dost)
      ..registerSingleton<EventsRepository>(events)
      ..registerSingleton<NotificationsRepository>(_NoNotifications());
    registerDostFeature();
    registerEventsFeature();
    registerNotificationsFeature();
  });
  tearDown(sl.reset);

  /// Home with its rails loaded; English unless [strings] is given. The
  /// blocs are made inside the test so their events run on its clock.
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final places = _NoPlace();
    location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    final profile = MyProfileBloc(getMyProfile: GetMyProfile(_NoProfile()))
      ..add(const MyProfileRequested());
    final spas = SpaListBloc(browseSpas: BrowseSpas(spaRepo))
      ..add(SpaListRequested(location.state.city));
    addTearDown(location.close);
    addTearDown(profile.close);
    addTearDown(spas.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: location),
              BlocProvider.value(value: profile),
              BlocProvider.value(value: spas),
            ],
            child: HomeTab(onGoTab: (_) {}, onCompleteProfile: () {}),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Scrolls Home down until [finder] is built and on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('Home in English: hello, tiles, rails and the ₹9 banner', (
    tester,
  ) async {
    final en = AppStrings.english.home;
    await pump(tester);
    final city = location.state.city;

    expect(tester.takeException(), isNull);
    expect(find.text(en.greeting('')), findsOneWidget);
    expect(find.text('What’s up? 😎'), findsOneWidget);
    expect(find.text(en.planIn(city)), findsOneWidget);
    expect(find.text(en.nudgeTitle), findsOneWidget);
    expect(find.text(en.findMatch), findsOneWidget);
    expect(find.text(en.newPeopleIn(city)), findsOneWidget);
    expect(find.text(en.partiesIn(city)), findsOneWidget);

    // Further down, one section at a time.
    await scrollTo(tester, find.text(en.noSpasIn(city)));
    expect(find.text(en.spasNearYou), findsOneWidget);
    await scrollTo(tester, find.text(en.noPartiesIn(city)));
    expect(find.text(en.partiesNearYou), findsOneWidget);
    await scrollTo(tester, find.text(en.hostBannerTitle));
    expect(find.text(en.hostBannerBody), findsOneWidget);
    await scrollTo(tester, find.text(en.homesNearYou));
    expect(find.text(en.roomsNearYou), findsOneWidget);
    expect(find.text(en.seeAll), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Home tab in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.home;
    await pump(tester, strings: AppStrings.hinglish);
    final city = location.state.city;

    expect(tester.takeException(), isNull);
    expect(find.text('Kya scene hai? 😎'), findsOneWidget);
    expect(find.text('Aaj $city mein kya plan hai?'), findsOneWidget);
    expect(
      find.text('Profile complete kar, matching unlock kar 🔓'),
      findsOneWidget,
    );
    expect(find.text('Match dhoondo'), findsOneWidget);
    expect(find.text('$city ke naye log'), findsOneWidget);
    expect(find.text('$city ki parties, mixers aur meetups'), findsOneWidget);

    await scrollTo(
      tester,
      find.text('$city mein abhi koi spa nahi — jald aa rahe hain 🌱'),
    );
    expect(find.text(hi.spasNearYou), findsOneWidget);
    expect(find.text(hi.seeAll), findsWidgets);
    await scrollTo(
      tester,
      find.text('$city mein abhi koi party nahi 😴 — pehli tu hi host kar!'),
    );
    await scrollTo(tester, find.text('Khud ki party host kar — sirf ₹9'));
    expect(
      find.text('Open mic, game night, trek — apna crowd bana 🎉'),
      findsOneWidget,
    );
    await scrollTo(tester, find.text(hi.homesNearYou));
    expect(find.text(hi.homesNearYouHint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline rails say so and offer a retry, in Hinglish', (
    tester,
  ) async {
    final common = AppStrings.hinglish.common;
    spaRepo.answer = Left(NetworkFailure());
    events.answer = Left(NetworkFailure());
    await pump(tester, strings: AppStrings.hinglish);

    // The spa rail, then the party rail below it.
    await scrollTo(tester, find.text(common.noInternet).first);
    expect(find.text(common.retry), findsWidgets);
    await scrollTo(tester, find.text(AppStrings.hinglish.home.partiesNearYou));
    await scrollTo(tester, find.text(common.noInternet).last);
    expect(find.text(common.noInternet), findsNWidgets(2));
    expect(find.text(common.retry), findsNWidgets(2));
  });
}

class _Spas implements SpaRepository {
  Either<Failure, List<Spa>> answer = const Right([]);

  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async => answer;
}

class _Events implements EventsRepository {
  Either<Failure, List<Event>> answer = const Right([]);

  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) async => answer;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoNotifications implements NotificationsRepository {
  @override
  Future<Either<Failure, NotificationInbox>> inbox() async =>
      const Right(NotificationInbox());
  @override
  Future<Either<Failure, int>> unreadCount() async => const Right(0);
  @override
  Future<Either<Failure, int>> markRead(String? id) async => const Right(0);
}

class _NoPlace implements LocationRepository {
  @override
  Future<UserLocation?> saved() async => null;
  @override
  Future<Either<Failure, UserLocation>> detect() async =>
      Left(Failure(message: 'no gps'));
  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}

class _NoProfile implements MyProfileRepository {
  @override
  Future<Either<Failure, MyProfile?>> mine() async => const Right(null);
  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) async =>
      Right(profile);
}
