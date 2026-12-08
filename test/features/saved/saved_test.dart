import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/utils/string_constants.dart';
import 'package:rasa/features/saved/data/datasources/saved_local_data_source.dart';
import 'package:rasa/features/saved/data/models/saved_place_model.dart';
import 'package:rasa/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/usecases/saved_usecases.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/saved/presentation/pages/saved_page.dart';
import 'package:rasa/features/saved/presentation/widgets/save_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/preview.dart';

SavedPlace _place(int i, {PlaceKind kind = PlaceKind.spa}) => SavedPlace(
  kind: kind,
  id: '$i',
  title: 'Place $i',
  place: 'Vijay Nagar',
  photo: 'https://cdn.example.com/$i.jpg',
);

void main() {
  late PrefUtils prefs;
  late SavedLocalDataSource local;
  late SavedRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PrefUtils();
    await prefs.init();
    local = SavedLocalDataSourceImpl(prefs: prefs);
    // PrefUtils is shared, so start each test with empty lists.
    await local.clearAll();
    repository = SavedRepositoryImpl(local: local);
  });

  SavedBloc build() => SavedBloc(
    getPlaces: GetSavedPlaces(repository),
    toggle: ToggleSavedPlace(repository),
    remember: RememberPlace(repository),
  );

  Future<PlaceShelf> shelf() async =>
      (await repository.places()).getOrElse((f) => throw f);

  test('the model survives a round trip', () {
    const json = {
      'kind': 'stay',
      'id': 's1',
      'title': 'Lake house',
      'place': 'Bhopal',
      'photo': 'a.jpg',
    };
    final entity = SavedPlaceModel.fromJson(json).toEntity();
    expect(entity.kind, PlaceKind.stay);
    expect(SavedPlaceModel.fromEntity(entity).toJson(), json);
  });

  test('toggle saves newest first, and the second tap removes', () async {
    await repository.toggle(_place(1));
    await repository.toggle(_place(2));
    expect((await shelf()).saved.map((p) => p.id), ['2', '1']);
    await repository.toggle(_place(1));
    expect((await shelf()).saved.map((p) => p.id), ['2']);
    // The same id of another kind is another place.
    expect((await shelf()).isSaved(PlaceKind.event, '2'), isFalse);
  });

  test('recent keeps the last 12, without repeats', () async {
    for (var i = 0; i < 15; i++) {
      await repository.remember(_place(i));
    }
    await repository.remember(_place(5));
    final recent = (await shelf()).recent.map((p) => p.id).toList();
    expect(recent, hasLength(12));
    expect(recent.first, '5');
    expect(recent.where((id) => id == '5'), hasLength(1));
  });

  test('a damaged list reads as empty; sign-out clears both', () async {
    await prefs.setJsonString(
      key: StringConstants.savedPlaces,
      jsonValue: '{not json',
    );
    expect((await shelf()).saved, isEmpty);
    await repository.toggle(_place(1));
    await repository.remember(_place(1));
    await local.clearAll();
    expect(await shelf(), const PlaceShelf());
  });

  test('two quick taps on two hearts keep both', () async {
    final bloc = build()
      ..add(SavedToggled(_place(1)))
      ..add(SavedToggled(_place(2)));
    await bloc.stream.firstWhere((s) => s.shelf.saved.length == 2);
    expect((await shelf()).saved, hasLength(2));
    await bloc.close();
  });

  Future<SavedBloc> pump(
    WidgetTester tester,
    Widget home, {
    ThemeData? theme,
  }) async {
    final bloc = build()..add(const SavedStarted());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: home,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return bloc;
  }

  testWidgets('the heart fills, and says what a tap does', (tester) async {
    final words = AppStrings.english.saved;
    await pump(tester, Scaffold(body: SaveButton(place: _place(1))));
    await tester.tap(find.byTooltip(words.save));
    await tester.pumpAndSettle();
    expect(find.byTooltip(words.remove), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });

  testWidgets('without the app-wide bloc there is no heart', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SaveButton(place: _place(1))),
      ),
    );
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('the page: empty, then saved and recent', (tester) async {
    final words = AppStrings.english.saved;
    usePhone(tester, width: 360, height: 800);
    await preparePreview(tester);
    final bloc = await pump(tester, const SavedPage());
    await shoot(tester, 'saved_empty');
    expect(find.text(words.emptyTitle), findsOneWidget);

    bloc
      ..add(SavedToggled(_place(1)))
      ..add(PlaceOpened(_place(1)))
      ..add(PlaceOpened(_place(2, kind: PlaceKind.event)));
    await tester.pumpAndSettle();
    await shoot(tester, 'saved_full');
    expect(find.text(words.emptyTitle), findsNothing);
    expect(find.byKey(const Key('saved_spa_1')), findsOneWidget);
    // Saved places are not listed twice.
    expect(find.byKey(const Key('recent_spa_1')), findsNothing);
    expect(find.byKey(const Key('recent_event_2')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('a full board on a small phone: $name', (tester) async {
      usePhone(tester, width: 360, height: 1500);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await preparePreview(tester);
      final bloc = await pump(tester, const SavedPage(), theme: theme);
      for (var i = 0; i < 5; i++) {
        bloc.add(SavedToggled(_place(i, kind: PlaceKind.values[i % 3])));
      }
      for (var i = 5; i < 9; i++) {
        bloc.add(PlaceOpened(_place(i, kind: PlaceKind.values[i % 3])));
      }
      await tester.pumpAndSettle();
      await shoot(tester, 'saved_board_$name');
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 5; i++) {
        final kind = PlaceKind.values[i % 3].name;
        expect(find.byKey(Key('saved_${kind}_$i')), findsOneWidget);
      }
      // A tap on a heart takes its photo off the board.
      await tester.tap(find.byKey(const Key('save_spa_0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('saved_spa_0')), findsNothing);
    });
  }
}
