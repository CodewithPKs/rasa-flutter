import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';

import '../../helpers/preview.dart';

/// Builds a page on a small phone with large text, light in English and dark
/// in Hinglish, scrolls it to its end and fails on any layout error. With
/// previews on it also writes `<name>_light.png`, `<name>_dark.png` and, for
/// a page that scrolls, `…_end.png`.
///
/// [wrap] puts app-wide blocs above the app; [act] runs before the picture.
void lookTest(
  String name,
  Widget Function() page, {
  Widget Function(Widget app)? wrap,
  Future<void> Function(WidgetTester tester, AppStrings words)? act,
}) {
  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    testWidgets('$name fits a small phone with large text, $look', (
      tester,
    ) async {
      usePhone(tester, width: 360, height: 780);
      await preparePreview(tester);
      final words = dark ? AppStrings.hinglish : AppStrings.english;
      final app = MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: AppStringsScope(strings: words, child: child!),
        ),
        home: page(),
      );
      await tester.pumpWidget(wrap == null ? app : wrap(app));
      // Never pumpAndSettle here: a loading skeleton shimmers forever.
      await settle(tester);
      await act?.call(tester, words);
      expect(tester.takeException(), isNull);
      await shoot(tester, '${name}_$look');

      final lists = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      for (final e in lists.evaluate().toList()) {
        final position =
            ((e as StatefulElement).state as ScrollableState).position;
        if (position.maxScrollExtent < 24) continue;
        // A lazy list learns its length as it goes.
        for (var i = 0; i < 12 && position.extentAfter > 0; i++) {
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        await shoot(tester, '${name}_${look}_end');
        break;
      }
    });
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}
