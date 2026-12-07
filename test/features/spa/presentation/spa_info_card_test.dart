import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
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
  final en = AppStrings.english.spa;
  final week = [
    for (var d = 0; d < 7; d++)
      SpaHours(weekday: d, open: '10:00', close: '20:00'),
  ];
  // Tuesday 1 Dec 2026, 11 AM.
  final tue11 = DateTime(2026, 12, 1, 11);

  /// English unless [strings] is given.
  Future<void> pump(WidgetTester tester, Spa spa, {AppStrings? strings}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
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
    expect(find.text(en.openUntil('8:00 PM')), findsOneWidget);
    expect(find.text('Open now · till 8:00 PM'), findsOneWidget);
    expect(find.text(en.everyDay('10:00 AM – 8:00 PM')), findsOneWidget);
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
    expect(find.text(en.everyDay('10:00 AM – 8:00 PM')), findsNothing);
  });

  testWidgets('a closed day reads "Closed" in the week', (tester) async {
    await pump(
      tester,
      _spa(
        hours: [
          for (final h in week)
            h.weekday == 0
                ? const SpaHours(
                    weekday: 0,
                    open: '10:00',
                    close: '20:00',
                    closed: true,
                  )
                : h,
        ],
      ),
    );
    expect(find.text(en.tapForAllDays), findsOneWidget);
    await tester.tap(find.byKey(const Key('spaInfo_hours')));
    await tester.pump();
    expect(find.text(en.closed), findsOneWidget);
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
    expect(find.text(en.addressCopied), findsOneWidget);
  });

  testWidgets('without hours only the address row shows', (tester) async {
    await pump(tester, _spa());
    expect(find.byKey(const Key('spaInfo_hours')), findsNothing);
    expect(find.byKey(const Key('spaInfo_address')), findsOneWidget);
  });

  testWidgets('in Hinglish: status, summary and the copy button', (
    tester,
  ) async {
    final hi = AppStrings.hinglish.spa;
    await pump(tester, _spa(hours: week), strings: AppStrings.hinglish);
    expect(find.text('Abhi khula hai · 8:00 PM tak'), findsOneWidget);
    expect(find.text(hi.everyDay('10:00 AM – 8:00 PM')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('spaInfo_copyAddress')))
          .tooltip,
      hi.copyAddress,
    );
  });
}
