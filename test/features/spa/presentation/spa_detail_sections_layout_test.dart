import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_info_card.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_photo_gallery.dart';
import 'package:rasa/features/spa/presentation/widgets/therapist_card.dart';

/// The new spa-page sections on a small phone with large text: nothing may
/// overflow.
void main() {
  testWidgets('narrow screen + 1.3x text lays out without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    const spa = Spa(
      id: 's1',
      name: 'Opal Spa',
      description: 'A calm day spa.',
      city: 'Bhopal',
      area: 'Arera Colony',
      addressLine: '1st Floor, Above the long-named sweets shop, Arera Colony',
      photos: [],
      homeVisitAvailable: false,
      coupleFriendly: false,
      ratingAvg: 0,
      ratingCount: 0,
      licenceNo: 'L-1',
      workingHours: [
        SpaHours(weekday: 0, open: '10:00', close: '20:00', closed: true),
        SpaHours(weekday: 1, open: '09:30', close: '21:30'),
        SpaHours(weekday: 2, open: '10:00', close: '20:00'),
        SpaHours(weekday: 3, open: '10:00', close: '20:00'),
        SpaHours(weekday: 4, open: '10:00', close: '20:00'),
        SpaHours(weekday: 5, open: '10:00', close: '20:00'),
        SpaHours(weekday: 6, open: '11:00', close: '22:00'),
      ],
    );
    const team = [
      Therapist(
        name: 'Anjali Venkataraman',
        gender: 'female',
        specialities: ['Swedish', 'Aromatherapy', 'Facial'],
        experienceYears: 12,
      ),
      Therapist(name: 'Rahul', gender: 'male', experienceYears: 6),
      Therapist(name: 'Lady', gender: 'female'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: ListView(
              children: [
                const SpaPhotoGallery(photos: []),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SpaInfoCard(spa: spa, now: DateTime(2026, 12, 1, 21)),
                      const SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final t in team) ...[
                                TherapistCard(therapist: t),
                                const SizedBox(width: 10),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('spaInfo_hours')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.text(AppStrings.english.spa.opensTomorrow('10:00 AM')),
      findsOneWidget,
    );
    expect(find.text('Sun'), findsOneWidget);
  });
}
