import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/presentation/widgets/city_list.dart';

void main() {
  Future<void> pump(WidgetTester tester, ValueChanged<RasaCity> onPick) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ListView(
            children: [CityList(current: 'Indore', onPick: onPick)],
          ),
        ),
      ),
    );
  }

  testWidgets('popular cities first, your own city always shown', (
    tester,
  ) async {
    await pump(tester, (_) {});
    expect(
      find.text(AppStrings.english.location.popularCities),
      findsOneWidget,
    );
    expect(find.byKey(const Key('city_Mumbai')), findsOneWidget);
    expect(find.byKey(const Key('city_Indore')), findsOneWidget);
    expect(find.byKey(const Key('city_Kochi')), findsNothing);
  });

  testWidgets('search by city or state, then pick', (tester) async {
    RasaCity? picked;
    await pump(tester, (c) => picked = c);
    await tester.enterText(find.byType(TextField), 'kerala');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('city_Kochi')), findsOneWidget);
    expect(find.byKey(const Key('city_Mumbai')), findsNothing);
    await tester.tap(find.byKey(const Key('city_Kochi')));
    expect(picked?.name, 'Kochi');
  });

  testWidgets('no match says to pick the nearest city', (tester) async {
    await pump(tester, (_) {});
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(AppStrings.english.location.noCityMatch), findsOneWidget);
  });
}
