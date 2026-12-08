import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/failures/location_failures.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/pages/location_onboarding_page.dart';
import 'package:rasa/features/location/presentation/utils/location_failure_message.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';

import '../profile/look.dart';

class _FakeLocations implements LocationRepository {
  UserLocation? stored;
  Either<Failure, UserLocation> detectAnswer = Right(
    UserLocation.fromGps(22.75, 75.89), // Indore
  );

  @override
  Future<UserLocation?> saved() async => stored;

  @override
  Future<Either<Failure, UserLocation>> detect() async => detectAnswer;

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async {
    stored = location;
    return Right(location);
  }
}

void main() {
  late _FakeLocations repo;

  setUp(() => repo = _FakeLocations());

  /// [home] the way `App` shows it: the app-wide bloc above (restoring
  /// what [repo] has saved), the words in the MaterialApp builder (English
  /// unless [strings] is given). The bloc is made inside the test so its work
  /// runs on the test's clock.
  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    AppStrings? strings,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bloc = LocationBloc(
      getSaved: GetSavedLocation(repo),
      detect: DetectLocation(repo),
      save: SaveLocation(repo),
    )..add(const LocationStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => AppStringsScope(
            strings: strings ?? AppStrings.english,
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('onboarding page', () {
    testWidgets('speaks Hinglish when the user picked it', (tester) async {
      await pump(
        tester,
        const LocationOnboardingPage(),
        strings: AppStrings.hinglish,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Tu kahan hai?'), findsOneWidget);
      expect(
        find.text(AppStrings.hinglish.location.whyLocation),
        findsOneWidget,
      );
      expect(find.text('Meri location use karo'), findsOneWidget);
      expect(find.text('ya city pick kar'), findsOneWidget);
      // City names are data: the same in every language.
      expect(find.byKey(const Key('city_Mumbai')), findsOneWidget);
      expect(find.text('Mumbai'), findsOneWidget);
    });

    testWidgets('is in English by default', (tester) async {
      await pump(tester, const LocationOnboardingPage());

      final words = AppStrings.english.location;
      expect(find.text(words.whereAreYou), findsOneWidget);
      expect(find.text(words.useCurrentLocation), findsOneWidget);
      expect(find.text(words.popularCities), findsOneWidget);
    });

    testWidgets('GPS switched off: says so in the app language', (
      tester,
    ) async {
      repo.detectAnswer = Left(LocationServiceOffFailure());
      await pump(tester, const LocationOnboardingPage());

      await tester.tap(find.byKey(const Key('location_useGps')));
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.english.location.locationOff),
        findsOneWidget,
      );
    });
  });

  group('location chip and switcher', () {
    testWidgets('a GPS fix reads "Near you · city"; picking a city in the '
        'sheet switches to it', (tester) async {
      repo.stored = UserLocation.fromGps(22.75, 75.89);
      await pump(tester, const Scaffold(body: Center(child: LocationChip())));

      expect(
        find.text(AppStrings.english.location.nearYou('Indore')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('location_chip')));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.english.location.exploreWhere),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('city_Mumbai')));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.english.location.exploreWhere), findsNothing);
      expect(find.text('Mumbai'), findsOneWidget);
      expect(repo.stored?.city, 'Mumbai');
    });

    testWidgets('the chip and the sheet speak Hinglish', (tester) async {
      repo.stored = UserLocation.fromGps(22.75, 75.89);
      await pump(
        tester,
        const Scaffold(body: Center(child: LocationChip())),
        strings: AppStrings.hinglish,
      );

      expect(find.text('Tere paas · Indore'), findsOneWidget);

      await tester.tap(find.byKey(const Key('location_chip')));
      await tester.pumpAndSettle();

      expect(find.text('Kahan chalna hai?'), findsOneWidget);
      expect(find.text('Meri location use karo'), findsOneWidget);
    });
  });

  testWidgets('GPS switched off in the sheet: the sheet itself says so', (
    tester,
  ) async {
    repo
      ..stored = UserLocation.ofCity(cityNamed('Mumbai')!)
      ..detectAnswer = Left(LocationServiceOffFailure());
    await pump(tester, const Scaffold(body: Center(child: LocationChip())));
    await tester.tap(find.byKey(const Key('location_chip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('locationSheet_error')), findsNothing);

    await tester.tap(find.text(AppStrings.english.location.useCurrentLocation));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('locationSheet_error')), findsOneWidget);
    expect(find.text(AppStrings.english.location.locationOff), findsOneWidget);
    expect(repo.stored?.city, 'Mumbai');
  });

  testWidgets('the chip is tall enough for a thumb', (tester) async {
    await pump(tester, const Scaffold(body: Center(child: LocationChip())));
    expect(
      tester.getSize(find.byKey(const Key('location_chip'))).height,
      greaterThanOrEqualTo(48),
    );
  });

  Widget withLocation(Widget app) => BlocProvider(
    create: (_) => LocationBloc(
      getSaved: GetSavedLocation(repo),
      detect: DetectLocation(repo),
      save: SaveLocation(repo),
    )..add(const LocationStarted()),
    child: app,
  );
  lookTest(
    'location_onboarding',
    LocationOnboardingPage.new,
    wrap: withLocation,
  );
  lookTest(
    'location_sheet',
    () => const Scaffold(body: Center(child: LocationChip())),
    wrap: withLocation,
    act: (tester, _) async {
      await tester.tap(find.byKey(const Key('location_chip')));
      await settle(tester);
    },
  );

  group('locationFailureMessage', () {
    test('maps every location failure, in both languages', () {
      final en = AppStrings.english;
      final hi = AppStrings.hinglish;

      expect(
        locationFailureMessage(LocationPermissionFailure(), en),
        en.location.permissionDenied,
      );
      expect(
        locationFailureMessage(
          LocationPermissionFailure(permanently: true),
          en,
        ),
        en.location.permissionBlocked,
      );
      expect(
        locationFailureMessage(LocationUnavailableFailure(), hi),
        'Location nahi mil paayi — city pick kar lo 👇',
      );
      expect(
        locationFailureMessage(LocationServiceOffFailure(), hi),
        'Phone ka location off hai — turn it on, ya city pick kar lo 👇',
      );
      expect(
        locationFailureMessage(NetworkFailure(), hi),
        hi.common.noInternet,
      );
    });
  });
}
