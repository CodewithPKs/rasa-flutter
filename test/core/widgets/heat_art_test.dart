import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/art/heat_art.dart';
import 'package:rasa/core/widgets/rasa_mark.dart';

void main() {
  Widget host(Widget child, {bool still = false}) => MaterialApp(
    theme: AppTheme.dark,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Center(child: child),
    ),
  );

  testWidgets('the mark is a square of the size asked for', (tester) async {
    await tester.pumpWidget(host(const RasaMark(size: 48)));
    expect(tester.getSize(find.byType(RasaMark)), const Size.square(48));
    expect(
      find.byType(RasaMark),
      paints
        ..path()
        ..path()
        ..path(),
    );
  });

  for (final scene in HeatScene.values) {
    testWidgets('$scene plays once and then rests', (tester) async {
      await tester.pumpWidget(
        host(SizedBox(width: 300, height: 200, child: HeatArt(scene: scene))),
      );
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('$scene is still with less motion', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(width: 300, height: 200, child: HeatArt(scene: scene)),
          still: true,
        ),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
