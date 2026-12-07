import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/shell/presentation/widgets/mela_tab_bar.dart';

void main() {
  /// English unless [strings] is given; taps land in [tapped].
  Future<void> pump(
    WidgetTester tester,
    List<int> tapped, {
    AppStrings? strings,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      builder: strings == null
          ? null
          : (context, child) =>
                AppStringsScope(strings: strings, child: child!),
      home: Scaffold(
        bottomNavigationBar: MelaTabBar(index: 0, onTap: tapped.add),
      ),
    ),
  );

  testWidgets('four labelled tabs around the heart; taps report the index', (
    tester,
  ) async {
    final en = AppStrings.english.shell;
    final tapped = <int>[];
    await pump(tester, tapped);

    expect(tester.takeException(), isNull);
    for (final label in [en.home, en.spa, en.events, en.me]) {
      expect(find.text(label), findsOneWidget);
    }
    // The heart (Discover) shows no label.
    expect(find.text(en.discover), findsNothing);

    await tester.tap(find.text(en.events));
    await tester.tap(find.byIcon(Icons.favorite_rounded));
    expect(tapped, [3, 2]);
  });

  testWidgets('the tab bar in Hinglish keeps the tab names', (tester) async {
    final hi = AppStrings.hinglish.shell;
    await pump(tester, [], strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    for (final label in [hi.home, hi.spa, hi.events, hi.me]) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
