import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/events/presentation/pages/events_page.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/home/presentation/pages/explore_search_page.dart';
import 'package:rasa/features/home/presentation/pages/home_tab.dart';
import 'package:rasa/features/home/presentation/utils/place_search.dart';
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
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';

import '../../helpers/fake_dost.dart';
import '../../helpers/fake_stays.dart';
import '../../helpers/preview.dart';

const _spa = Spa(
  id: 'sp1',
  name: 'Saffron Room',
  description: '',
  city: 'Indore',
  area: 'Vijay Nagar',
  addressLine: '',
  photos: ['https://cdn.example.com/spa.jpg'],
  homeVisitAvailable: true,
  coupleFriendly: true,
  licenceVerified: true,
  ratingAvg: 4.8,
  ratingCount: 120,
  licenceNo: 'L1',
  distanceMeters: 2300,
);

Event _event(String id, String title, int day) => Event(
  id: id,
  title: title,
  description: '',
  city: 'Indore',
  venue: 'The Courtyard',
  lng: 0,
  lat: 0,
  startAt: DateTime(2030, 1, day, 19, 30),
  priceMinor: 49900,
  capacity: 40,
  ticketsSold: 12,
  photos: const ['https://cdn.example.com/event.jpg'],
  houseRules: const [],
  minAge: 21,
  maxAge: 45,
  nearbyEnabled: true,
);

void main() {
  late LocationBloc location;
  late _Events events;
  late _Spas spaRepo;
  late _Stays stays;
  late _Saved saved;
  var discoverOpened = 0;

  setUp(() {
    discoverOpened = 0;
    // Dost's card stays hidden: its status fails quietly.
    final dost = FakeDostRepository()..statusFailure = NetworkFailure();
    events = _Events();
    spaRepo = _Spas();
    stays = _Stays();
    saved = _Saved();
    sl
      ..registerSingleton<DostRepository>(dost)
      ..registerSingleton<EventsRepository>(events)
      ..registerSingleton<StaysRepository>(stays)
      ..registerSingleton<SavedRepository>(saved)
      ..registerSingleton<NotificationsRepository>(_NoNotifications());
    registerDostFeature();
    registerEventsFeature();
    registerStaysFeature();
    registerSavedFeature();
    registerNotificationsFeature();
  });
  tearDown(sl.reset);

  void fillCity() {
    spaRepo.answer = const Right([_spa, _spa]);
    events.answer = Right([
      _event('e1', 'Ghazals under the stars', 12),
      _event('e2', 'Supper club', 14),
      _event('e3', 'Vinyl night', 20),
      _event('e4', 'Sunday market', 21),
    ]);
    stays.answer = const Right([kTestStay]);
  }

  /// Explore with its lists loaded; English unless [strings] is given. The
  /// blocs are made inside the test so their events run on its clock.
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    ThemeData? theme,
    double width = 390,
    double height = 844,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width, height: height);
    await preparePreview(tester);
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
    final dost = sl<DostStatusBloc>()..add(const DostStatusRequested());
    final shelf = sl<SavedBloc>()..add(const SavedStarted());
    addTearDown(location.close);
    addTearDown(profile.close);
    addTearDown(spas.close);
    addTearDown(dost.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: location),
          BlocProvider.value(value: profile),
          BlocProvider.value(value: spas),
          BlocProvider.value(value: dost),
          BlocProvider.value(value: shelf),
        ],
        child: MaterialApp(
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
          home: Scaffold(
            body: SafeArea(
              child: HomeTab(
                onOpenDiscover: () => discoverOpened++,
                onCompleteProfile: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Scrolls the For you page down until [finder] is built and on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('home_forYou')),
              matching: find.byType(Scrollable),
            )
            .first,
      );

  testWidgets('For you: hello, the way to Discover, and what is on', (
    tester,
  ) async {
    final en = AppStrings.english.home;
    fillCity();
    await pump(tester);
    final city = location.state.city;

    expect(tester.takeException(), isNull);
    expect(find.text(en.greeting('', DateTime.now().hour)), findsOneWidget);
    expect(find.text(en.planIn(city)), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_meetStory')));
    expect(discoverOpened, 1);

    await scrollTo(tester, find.text(en.nudgeTitle));
    await scrollTo(tester, find.byKey(const Key('home_allEvents')));
    expect(find.text('Saffron Room'), findsWidgets);
    await scrollTo(tester, find.text('Vinyl night'));
    expect(find.text('Sunday market'), findsNothing, reason: 'three at most');
    await scrollTo(tester, find.text(kTestStay.title));
    await scrollTo(tester, find.byKey(const Key('home_hostBanner')));
    expect(find.text(en.hostBannerTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a city with nothing yet says so once and offers another', (
    tester,
  ) async {
    await pump(tester, strings: AppStrings.hinglish);
    final hi = AppStrings.hinglish.home;
    final city = location.state.city;

    expect(find.text('Kya scene hai?'), findsOneWidget);
    expect(find.text('Aaj $city mein kya plan hai?'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('home_changeCity')));
    expect(find.text(hi.arrivingIn(city)), findsOneWidget);
    expect(find.text(hi.spasNearYou), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('home_changeCity')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('home_changeCity')));
    await tester.pumpAndSettle();
    expect(
      find.text(AppStrings.hinglish.location.exploreWhere),
      findsOneWidget,
    );
  });

  testWidgets('only the empty section gets a quiet line', (tester) async {
    fillCity();
    spaRepo.answer = const Right([]);
    await pump(tester);
    await scrollTo(
      tester,
      find.text(AppStrings.english.home.noSpasIn(location.state.city)),
    );
    await scrollTo(tester, find.text('Supper club'));
  });

  testWidgets('offline sections say so and offer a retry, in Hinglish', (
    tester,
  ) async {
    final common = AppStrings.hinglish.common;
    spaRepo.answer = Left(NetworkFailure());
    events.answer = Left(NetworkFailure());
    stays.answer = Left(NetworkFailure());
    await pump(tester, strings: AppStrings.hinglish, height: 2400);

    expect(find.text(common.noInternet), findsNWidgets(3));
    expect(find.text(common.retry), findsNWidgets(3));

    stays.answer = const Right([kTestStay]);
    await tester.tap(find.text(common.retry).last);
    await tester.pumpAndSettle();
    expect(find.text(kTestStay.title), findsOneWidget);
  });

  testWidgets('the switch opens all spas, events and stays', (tester) async {
    fillCity();
    await pump(tester);
    for (final name in ['spas', 'events', 'stays', 'forYou']) {
      await tester.tap(find.byKey(Key('explore_$name')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: name);
      await shoot(tester, 'explore_$name');
    }
    await scrollTo(tester, find.byKey(const Key('home_allEvents')));
    await tester.tap(find.byKey(const Key('home_allEvents')));
    await tester.pumpAndSettle();
    expect(find.byType(EventsPage).hitTestable(), findsOneWidget);
  });

  testWidgets('places opened before come back on For you', (tester) async {
    fillCity();
    saved.shelf = const PlaceShelf(
      recent: [SavedPlace(kind: PlaceKind.spa, id: 'x', title: 'Old friend')],
    );
    await pump(tester);
    await scrollTo(tester, find.text('Old friend'));
  });

  testWidgets('search finds by name and area across all three', (tester) async {
    fillCity();
    await pump(tester);
    await tester.tap(find.byKey(const Key('home_search')));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreSearchPage), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'courtyard');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('found_event_e1')), findsOneWidget);
    expect(find.byKey(const Key('found_spa_sp1')), findsNothing);

    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text(AppStrings.english.home.noResultsTitle('zzz')),
      findsOneWidget,
    );
  });

  test('searchPlaces: every word must match, names that start first', () {
    const a = SavedPlace(
      kind: PlaceKind.spa,
      id: '1',
      title: 'The Lotus',
      place: 'Palasia',
    );
    const b = SavedPlace(
      kind: PlaceKind.stay,
      id: '2',
      title: 'Lotus House',
      place: 'Vijay Nagar',
    );
    expect(searchPlaces([a, b], 'lotus'), [b, a]);
    expect(searchPlaces([a, b], 'nagar  lotus'), [b]);
    expect(searchPlaces([a, b], '  '), isEmpty);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('Explore fits a small phone with large text: $name', (
      tester,
    ) async {
      fillCity();
      await pump(
        tester,
        theme: theme,
        width: 360,
        height: 2300,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Explore, the whole page: $name', (tester) async {
      fillCity();
      await pump(tester, theme: theme, height: 2100);
      await shoot(tester, 'explore_full_$name');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Explore in an empty city', (tester) async {
    await pump(tester, theme: AppTheme.light, height: 1400);
    await shoot(tester, 'explore_empty');
    expect(tester.takeException(), isNull);
  });
}

class _Stays extends FakeStaysRepository {
  Either<Failure, List<StayCard>> answer = const Right([]);

  @override
  Future<Either<Failure, List<StayCard>>> browse(StaySearch search) async =>
      answer;
}

class _Saved implements SavedRepository {
  PlaceShelf shelf = const PlaceShelf();

  @override
  Future<Either<Failure, PlaceShelf>> places() async => Right(shelf);
  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) async =>
      Right(shelf);
  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) async =>
      Right(shelf);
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
