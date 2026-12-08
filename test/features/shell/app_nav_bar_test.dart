import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/shell/presentation/widgets/app_nav_bar.dart';

import '../../helpers/preview.dart';

void main() {
  for (final (name, strings) in [
    ('English', AppStrings.english),
    ('Hinglish', AppStrings.hinglish),
  ]) {
    testWidgets('five named tabs on a small phone; taps report theirs: $name', (
      tester,
    ) async {
      usePhone(tester, width: 360, height: 640);
      final tapped = <ShellTab>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: AppStringsScope(strings: strings, child: child!),
          ),
          home: Scaffold(
            bottomNavigationBar: AppNavBar(
              current: ShellTab.explore,
              onTap: tapped.add,
            ),
          ),
        ),
      );
      final words = strings.shell;
      expect(tester.takeException(), isNull);
      for (final label in [
        words.explore,
        words.discover,
        words.bookings,
        words.messages,
        words.profile,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      for (final tab in ShellTab.values) {
        final item = find.byKey(Key('nav_${tab.name}'));
        expect(tester.getSize(item).height, greaterThanOrEqualTo(48));
        await tester.tap(item);
      }
      expect(tapped, ShellTab.values);
    });
  }
}
