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
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/pages/spa_list_tab.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_card.dart';

import '../../../helpers/preview.dart';
import '../../../helpers/fake_saved.dart';

Spa _spa(
  String id,
  String name, {
  bool home = false,
  double rating = 0,
  double? meters,
  List<String> photos = const [],
}) => Spa(
  id: id,
  name: name,
  description: '',
  city: 'Bhopal',
  area: 'Arera Colony',
  addressLine: '',
  photos: photos,
  homeVisitAvailable: home,
  coupleFriendly: false,
  licenceVerified: true,
  ratingAvg: rating,
  ratingCount: 1,
  licenceNo: 'L',
  distanceMeters: meters,
);

class _FakeSpas implements SpaRepository {
  Either<Failure, List<Spa>> answer = Right([
    _spa('s1', 'Opal Spa', home: true),
    _spa('s2', 'Lotus Spa'),
  ]);

  /// What was searched for.
  final List<String?> queries = [];

  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async {
    queries.add(query);
    return answer;
  }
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
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    bool showHeader = true,
    ThemeData? theme,
    double width = 390,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width);
    await preparePreview(tester);
    final saved = FakeSavedRepository().bloc();
    addTearDown(saved.close);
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
          body: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: location),
              BlocProvider.value(value: bloc),
              BlocProvider.value(value: saved),
            ],
            child: SpaListTab(showHeader: showHeader),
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
    await tester.ensureVisible(found);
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
    await tester.scrollUntilVisible(
      find.text('Lotus Spa'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await tester.pump();

    // Left to right along the row of chips.
    await tester.tap(await chip(tester, 'homeVisit'));
    await tester.pump();
    expect(find.text('Opal Spa'), findsOneWidget);
    expect(find.text('Lotus Spa'), findsNothing);

    await tester.tap(await chip(tester, 'couple'));
    await tester.pump();
    expect(find.text(en.emptyFilter), findsOneWidget);

    await tester.tap(find.byKey(const Key('spaList_showAll')));
    await tester.pump();
    expect(find.text('Opal Spa'), findsOneWidget);
  });

  testWidgets('the spa list in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.spa;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text(hi.filterAll), findsOneWidget);
    expect(find.text(hi.licensed), findsWidgets);
    expect(find.text('Arera Colony · ${hi.reviewCount(1)}'), findsWidgets);
    await tester.tap(await chip(tester, 'couple'));
    await tester.pump();
    expect(
      find.text('Doosra filter try karo, ya chhota search.'),
      findsOneWidget,
    );
  });

  testWidgets('offline: the app’s words and a retry', (tester) async {
    spas.answer = Left(NetworkFailure());
    await pump(tester, strings: AppStrings.hinglish);

    expect(find.text(AppStrings.hinglish.common.noInternet), findsOneWidget);
    expect(find.text(AppStrings.hinglish.common.retry), findsOneWidget);
  });

  testWidgets('inside Explore it has no title or location of its own', (
    tester,
  ) async {
    await pump(tester, showHeader: false);
    expect(find.text(AppStrings.english.spa.listTitle), findsNothing);
    expect(find.byType(LocationChip), findsNothing);
    expect(find.text('Opal Spa'), findsOneWidget);
  });

  testWidgets('typing searches on the server, once per query', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(EditableText), 'facial ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(seconds: 1));
    expect(spas.queries.skip(1), ['facial']);
  });

  testWidgets('the sort sheet puts the top rated first', (tester) async {
    final en = AppStrings.english.spa;
    spas.answer = Right([
      _spa('s1', 'Close Spa', meters: 200, rating: 3.9),
      _spa('s2', 'Great Spa', meters: 4000, rating: 4.9),
    ]);
    await pump(tester);
    expect(find.text(en.sortNearest), findsOneWidget);
    String first() =>
        tester.widgetList<SpaListCard>(find.byType(SpaListCard)).first.spa.name;
    expect(first(), 'Close Spa');
    await tester.tap(find.byKey(const Key('spaList_sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('spaList_sort_topRated')));
    await tester.pumpAndSettle();
    expect(find.text(en.sortTopRated), findsOneWidget);
    expect(first(), 'Great Spa');
  });

  testWidgets('without distances it never claims "Nearest"', (tester) async {
    await pump(tester);
    expect(find.text(AppStrings.english.spa.sortNearest), findsNothing);
    expect(find.text(AppStrings.english.spa.sortSuggested), findsOneWidget);
  });

  testWidgets('the rail card fills the height it is given', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 380,
            child: SpaMiniCard(spa: _spa('s1', 'Opal Spa')),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(SpaMiniCard)), const Size(184, 380));
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('the list fits a small phone with large text: $name', (
      tester,
    ) async {
      spas.answer = Right([
        _spa(
          's1',
          'The Banyan House Spa & Wellness',
          home: true,
          rating: 4.6,
          meters: 1200,
          photos: ['a'],
        ),
        _spa('s2', 'Lotus Spa', meters: 2600),
        _spa('s3', 'Opal Spa', rating: 4.2, meters: 5100, photos: ['c']),
      ]);
      await pump(tester, theme: theme, width: 360, textScale: 1.3);
      await shoot(tester, 'spa_list_$name');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -620));
      await tester.pump();
      await shoot(tester, 'spa_list_${name}_2');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
      await tester.pump();
      await tester.tap(await chip(tester, 'couple'));
      await tester.pump();
      await shoot(tester, 'spa_list_${name}_empty');
      expect(tester.takeException(), isNull);
    });
  }
}
