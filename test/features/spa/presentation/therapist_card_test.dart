import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/presentation/widgets/therapist_card.dart';

void main() {
  /// English unless [strings] is given.
  Future<void> pump(WidgetTester tester, Therapist t, {AppStrings? strings}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
          home: Scaffold(
            body: Center(child: TherapistCard(therapist: t)),
          ),
        ),
      );

  const anjali = Therapist(
    name: 'Anjali',
    gender: 'female',
    specialities: ['Swedish', 'Aromatherapy', 'Facial', 'Scrub'],
    experienceYears: 5,
  );

  testWidgets('shows the initial, name, gender · experience and top skills', (
    tester,
  ) async {
    final en = AppStrings.english.spa;
    await pump(tester, anjali);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Anjali'), findsOneWidget);
    expect(
      find.text('${en.female} · ${en.yearsExperience(5)}'),
      findsOneWidget,
    );
    expect(find.text('Female · 5 yrs exp'), findsOneWidget);
    expect(find.text('Swedish · Aromatherapy · Facial'), findsOneWidget);
  });

  testWidgets('in Hinglish the experience reads in saal', (tester) async {
    await pump(tester, anjali, strings: AppStrings.hinglish);
    expect(find.text('Female · 5 saal exp'), findsOneWidget);
  });

  testWidgets('with nothing extra it shows just the name', (tester) async {
    await pump(tester, const Therapist(name: 'Lady', gender: 'other'));
    expect(find.text('Lady'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
    expect(find.textContaining('yrs'), findsNothing);
  });
}
