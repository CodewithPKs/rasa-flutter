import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/features/home/presentation/pages/explore_search_page.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';

import '../profile/look.dart';

const _places = [
  SavedPlace(
    kind: PlaceKind.spa,
    id: 's1',
    title: 'Lotus Courtyard Spa',
    place: 'Vijay Nagar',
    photo: 'https://img/spa.jpg',
  ),
  SavedPlace(
    kind: PlaceKind.event,
    id: 'e1',
    title: 'Sufi night on the old palace rooftop',
    place: 'Rajwada',
    photo: 'https://img/event.jpg',
  ),
  SavedPlace(
    kind: PlaceKind.stay,
    id: 'h1',
    title: 'Lake house',
    place: 'Vijay Nagar',
    photo: '',
  ),
  SavedPlace(
    kind: PlaceKind.stay,
    id: 'h2',
    title: 'Garden room',
    place: '',
    photo: 'https://img/stay.jpg',
  ),
];

ExploreSearchPage _page() =>
    const ExploreSearchPage(city: 'Indore', places: _places);

void main() {
  lookTest(
    'search_start',
    _page,
    act: (tester, words) async {
      expect(find.text(words.home.searchStart('Indore')), findsOneWidget);
      // Something to open before a word is typed.
      expect(find.byKey(const Key('start_spa_s1')), findsOneWidget);
    },
  );

  lookTest(
    'search_found',
    _page,
    act: (tester, _) async {
      await tester.enterText(find.byType(EditableText), 'vijay');
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('found_spa_s1')), findsOneWidget);
      expect(find.byKey(const Key('found_stay_h1')), findsOneWidget);
      expect(find.byKey(const Key('found_event_e1')), findsNothing);
      expect(find.byKey(const Key('start_spa_s1')), findsNothing);
    },
  );

  lookTest(
    'search_none',
    _page,
    act: (tester, words) async {
      await tester.enterText(find.byType(EditableText), 'zzz');
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(words.home.noResultsTitle('zzz')), findsOneWidget);
    },
  );

  testWidgets('a city with nothing loaded still says what to do', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExploreSearchPage(city: 'Indore', places: []),
      ),
    );
    await settle(tester);
    expect(
      find.text(AppStrings.english.home.searchStart('Indore')),
      findsOneWidget,
    );
  });
}
