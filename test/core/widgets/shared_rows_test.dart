import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/app_skeleton.dart';
import 'package:rasa/core/widgets/buttons/button_pair.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/form_helper/form_parts.dart';
import 'package:rasa/core/widgets/quiet_rows.dart';
import 'package:skeletonizer/skeletonizer.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    double width = 360,
    bool still = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );

  testWidgets('FactRow has a chevron and takes taps only with onTap', (
    tester,
  ) async {
    await pump(tester, const FactRow(icon: Icons.place, title: 'Old Palasia'));
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);

    var taps = 0;
    await pump(
      tester,
      FactRow(
        icon: Icons.place,
        title: 'Old Palasia',
        subtitle: 'Indore',
        onTap: () => taps++,
      ),
    );
    await tester.tap(find.text('Indore'));
    expect(taps, 1);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });

  testWidgets('QuietInvite opens what it offers', (tester) async {
    var taps = 0;
    await pump(
      tester,
      QuietInvite(title: 'Host', body: 'Your home', onTap: () => taps++),
    );
    await tester.tap(find.text('Your home'));
    expect(taps, 1);
  });

  testWidgets('LabelledTextField shows its value and reports changes', (
    tester,
  ) async {
    String? typed;
    await pump(
      tester,
      LabelledTextField(
        label: 'Title',
        value: 'Old',
        onChanged: (v) => typed = v,
      ),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Old'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'New');
    expect(typed, 'New');
  });

  testWidgets('PickerField shows the placeholder until something is picked', (
    tester,
  ) async {
    var taps = 0;
    Widget field(String? value) => PickerField(
      label: 'City',
      icon: Icons.location_city,
      placeholder: 'Pick a city',
      value: value,
      onTap: () => taps++,
    );
    await pump(tester, field(''));
    await tester.tap(find.text('Pick a city'));
    expect(taps, 1);
    await pump(tester, field('Indore'));
    expect(find.text('Pick a city'), findsNothing);
    expect(find.text('Indore'), findsOneWidget);
  });

  testWidgets('CountStepper stops at its limits', (tester) async {
    final changes = <int>[];
    Widget stepper(int value) => CountStepper(
      label: 'Guests',
      value: value,
      min: 1,
      max: 2,
      lessTooltip: 'Fewer',
      moreTooltip: 'More',
      onChanged: changes.add,
    );
    await pump(tester, stepper(1));
    await tester.tap(find.byTooltip('Fewer'));
    await tester.tap(find.byTooltip('More'));
    await pump(tester, stepper(2));
    await tester.tap(find.byTooltip('More'));
    await tester.tap(find.byTooltip('Fewer'));
    expect(changes, [2, 1]);
  });

  testWidgets('ButtonPair sits side by side, or stacks when narrow', (
    tester,
  ) async {
    final pair = ButtonPair(
      children: [
        SecondaryButton(label: 'Edit', onPressed: () {}),
        SecondaryButton(label: 'Pause', onPressed: () {}),
      ],
    );
    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    await pump(tester, pair);
    expect(top('Edit'), top('Pause'));
    await pump(tester, pair, width: 240);
    expect(top('Pause'), greaterThan(top('Edit')));
  });

  testWidgets('AppSkeleton holds still when the phone asks for less motion', (
    tester,
  ) async {
    Skeletonizer bones() =>
        tester.widget(find.byWidgetPredicate((w) => w is Skeletonizer));
    await pump(tester, const AppSkeleton(child: Text('Loading')));
    expect(bones().effect, isA<PulseEffect>());
    await pump(tester, const AppSkeleton(child: Text('Loading')), still: true);
    expect(bones().effect, isA<SolidColorEffect>());
  });
}
