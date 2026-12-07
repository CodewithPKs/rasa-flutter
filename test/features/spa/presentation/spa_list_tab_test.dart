import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/pages/spa_list_tab.dart';

Spa _spa(String id, String name, {bool home = false}) => Spa(
  id: id,
  name: name,
  description: '',
  city: 'Bhopal',
  area: 'Arera Colony',
  addressLine: '',
  photos: const [],
  homeVisitAvailable: home,
  coupleFriendly: false,
  licenceVerified: true,
  ratingAvg: 0,
  ratingCount: 1,
  licenceNo: 'L',
);

class _FakeSpas implements SpaRepository {
  Either<Failure, List<Spa>> answer = Right([
    _spa('s1', 'Opal Spa', home: true),
    _spa('s2', 'Lotus Spa'),
  ]);

  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async => answer;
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

void main() {
  late _FakeSpas spas;

  setUp(() => spas = _FakeSpas());

  /// The tab with its list loaded; English unless [strings] is given. The
  /// blocs are made inside the test so their events run on its clock.
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final places = _NoPlace();
    final location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    final bloc = SpaListBloc(browseSpas: BrowseSpas(spas))
      ..add(const SpaListRequested('Bhopal'));
    addTearDown(location.close);
    addTearDown(bloc.close);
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
              BlocProvider.value(value: bloc),
            ],
            child: const SpaListTab(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// The filter chip [name], scrolled into view in the row of chips.
  Future<Finder> chip(WidgetTester tester, String name) async {
    final found = find.byKey(Key('spaList_filter_$name'));
    await tester.scrollUntilVisible(
      found,
      100,
      scrollable: find.descendant(
        of: find.byKey(const Key('spaList_filters')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pump();
    return found;
  }

  testWidgets('lists spas; the home-visit chip narrows the list', (
    tester,
  ) async {
    final en = AppStrings.english.spa;
    await pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(en.listTitle), findsOneWidget);
    expect(find.text('Opal Spa'), findsOneWidget);
    expect(find.text('Lotus Spa'), findsOneWidget);

    // Left to right along the row of chips.
    await tester.tap(await chip(tester, 'homeVisit'));
    await tester.pump();
    expect(find.text('Opal Spa'), findsOneWidget);
    expect(find.text('Lotus Spa'), findsNothing);

    await tester.tap(await chip(tester, 'couple'));
    await tester.pump();
    expect(find.text(en.emptyFilter), findsOneWidget);

    expect(
      find.descendant(
        of: await chip(tester, 'under1000'),
        matching: find.text(en.filterUnder1000),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the spa list in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.spa;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text(hi.filterAll), findsOneWidget);
    expect(find.text(hi.licensed), findsNWidgets(2));
    expect(find.text('Arera Colony · ${hi.reviewCount(1)}'), findsNWidgets(2));
    await tester.tap(await chip(tester, 'couple'));
    await tester.pump();
    expect(
      find.text('Is filter mein abhi kuch nahi 🙈 — doosra try kar'),
      findsOneWidget,
    );

    expect(
      find.descendant(
        of: await chip(tester, 'under1000'),
        matching: find.text('₹1,000 se kam'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('offline: the app’s words and a retry', (tester) async {
    spas.answer = Left(NetworkFailure());
    await pump(tester, strings: AppStrings.hinglish);

    expect(find.text(AppStrings.hinglish.common.noInternet), findsOneWidget);
    expect(find.text(AppStrings.hinglish.common.retry), findsOneWidget);
  });
}
