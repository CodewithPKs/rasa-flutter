import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/presentation/widgets/therapist_card.dart';

void main() {
  Future<void> pump(WidgetTester tester, Therapist t) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(child: TherapistCard(therapist: t)),
      ),
    ),
  );

  testWidgets('shows the initial, name, gender · experience and top skills', (
    tester,
  ) async {
    await pump(
      tester,
      const Therapist(
        name: 'Anjali',
        gender: 'female',
        specialities: ['Swedish', 'Aromatherapy', 'Facial', 'Scrub'],
        experienceYears: 5,
      ),
    );
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Anjali'), findsOneWidget);
    expect(find.text('Female · 5 yrs exp'), findsOneWidget);
    expect(find.text('Swedish · Aromatherapy · Facial'), findsOneWidget);
  });

  testWidgets('with nothing extra it shows just the name', (tester) async {
    await pump(tester, const Therapist(name: 'Lady', gender: 'other'));
    expect(find.text('Lady'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
    expect(find.textContaining('yrs'), findsNothing);
  });
}
