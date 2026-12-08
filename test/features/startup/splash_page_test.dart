import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/startup/presentation/pages/splash_page.dart';

import '../../helpers/preview.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required VoidCallback onFinished,
    bool still = false,
    double width = 390,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width);
    await preparePreview(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: SplashPage(onFinished: onFinished),
      ),
    );
    await tester.pump();
  }

  testWidgets('starts as the lips alone, then finishes once', (tester) async {
    var finished = 0;
    await pump(tester, onFinished: () => finished++);
    expect(find.byKey(const Key('splash_lips')), findsOneWidget);
    expect(find.byKey(const Key('splash_kiss')), findsNothing);
    for (var i = 1; i <= 6; i++) {
      // shoot moves the clock by itself, but only when previews are on.
      await tester.pump(Duration(milliseconds: previewsOn ? 60 : 460));
      await shoot(tester, 'splash_$i');
      expect(tester.takeException(), isNull);
    }
    expect(finished, 0);
    await tester.pumpAndSettle();
    expect(finished, 1);
    expect(find.byKey(const Key('splash_lips')), findsNothing);
    expect(find.text(AppStrings.english.auth.tagline), findsOneWidget);
  });

  testWidgets('with less motion the finished picture shows at once', (
    tester,
  ) async {
    var finished = 0;
    await pump(
      tester,
      onFinished: () => finished++,
      still: true,
      width: 360,
      textScale: 1.3,
    );
    expect(find.text(AppStrings.english.auth.tagline), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 700));
    expect(finished, 1);
  });

  testWidgets('leaving before the end is fine', (tester) async {
    await pump(tester, onFinished: () => fail('it was gone'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
