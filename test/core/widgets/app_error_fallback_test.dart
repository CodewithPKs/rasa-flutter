import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/app_error_fallback.dart';

void main() {
  testWidgets('works with no MaterialApp above it', (tester) async {
    await tester.pumpWidget(const AppErrorFallback());
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.english.common.somethingBroke), findsOneWidget);
  });

  testWidgets('fits inside a scrolling list and a tiny box', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ListView(
            children: const [
              AppErrorFallback(),
              SizedBox(width: 60, height: 30, child: AppErrorFallback()),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.text(AppStrings.english.common.partDidNotLoad),
      findsNWidgets(2),
    );
  });
}
