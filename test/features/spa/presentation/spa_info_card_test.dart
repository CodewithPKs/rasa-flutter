import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_info_card.dart';

Spa _spa({List<SpaHours> hours = const []}) => Spa(
  id: 's1',
  name: 'Opal Spa',
  description: '',
  city: 'Bhopal',
  area: 'Arera Colony',
  addressLine: '1st Floor',
  photos: const [],
  homeVisitAvailable: false,
  coupleFriendly: false,
  ratingAvg: 0,
  ratingCount: 0,
  licenceNo: 'L-1',
  workingHours: hours,
);

void main() {
  final week = [
    for (var d = 0; d < 7; d++)
      SpaHours(weekday: d, open: '10:00', close: '20:00'),
  ];
  // Tuesday 1 Dec 2026, 11 AM.
  final tue11 = DateTime(2026, 12, 1, 11);

  Future<void> pump(WidgetTester tester, Spa spa) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: SingleChildScrollView(
          child: SpaInfoCard(spa: spa, now: tue11),
        ),
      ),
    ),
  );

  testWidgets('shows today’s status, the weekly summary and the address', (
    tester,
  ) async {
    await pump(tester, _spa(hours: week));
    expect(find.text('Open now · till 8:00 PM'), findsOneWidget);
    expect(find.text('Every day · 10:00 AM – 8:00 PM'), findsOneWidget);
    expect(find.text('1st Floor, Arera Colony, Bhopal'), findsOneWidget);
  });

  testWidgets('tapping the hours lists every day', (tester) async {
    await pump(tester, _spa(hours: week));
    await tester.tap(find.byKey(const Key('spaInfo_hours')));
    await tester.pump();
    for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(d), findsOneWidget);
    }
    expect(find.text('10:00 AM – 8:00 PM'), findsNWidgets(7));
    expect(find.text('Every day · 10:00 AM – 8:00 PM'), findsNothing);
  });

  testWidgets('copy puts the address on the clipboard and confirms', (
    tester,
  ) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pump(tester, _spa(hours: week));
    await tester.tap(find.byKey(const Key('spaInfo_copyAddress')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(copied, '1st Floor, Arera Colony, Bhopal');
    expect(find.text('Address copied 📋'), findsOneWidget);
  });

  testWidgets('without hours only the address row shows', (tester) async {
    await pump(tester, _spa());
    expect(find.byKey(const Key('spaInfo_hours')), findsNothing);
    expect(find.byKey(const Key('spaInfo_address')), findsOneWidget);
  });
}
