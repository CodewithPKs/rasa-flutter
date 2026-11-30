import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/utils/spa_info.dart';

List<SpaHours> everyDay(String open, String close) => [
  for (var d = 0; d < 7; d++) SpaHours(weekday: d, open: open, close: close),
];

Spa spaWith({String addressLine = '', String area = '', String city = ''}) =>
    Spa(
      id: 's',
      name: 'S',
      description: '',
      city: city,
      area: area,
      addressLine: addressLine,
      photos: const [],
      homeVisitAvailable: false,
      coupleFriendly: false,
      ratingAvg: 0,
      ratingCount: 0,
      licenceNo: 'L',
    );

void main() {
  // 1 Dec 2026 is a Tuesday; 5 Dec a Saturday.
  final tue = DateTime(2026, 12, 1);
  final sat = DateTime(2026, 12, 5);

  test('the test dates fall on the expected weekdays', () {
    expect(tue.weekday, DateTime.tuesday);
    expect(sat.weekday, DateTime.saturday);
  });

  test('formatClock turns 24-hour times into 12-hour ones', () {
    expect(formatClock('00:00'), '12:00 AM');
    expect(formatClock('09:30'), '9:30 AM');
    expect(formatClock('12:00'), '12:00 PM');
    expect(formatClock('20:00'), '8:00 PM');
  });

  group('openStatus', () {
    final week = everyDay('10:00', '20:00');

    test('open during hours, with the closing time', () {
      final s = openStatus(week, tue.add(const Duration(hours: 11)))!;
      expect(s.isOpen, true);
      expect(s.label, 'Open now · till 8:00 PM');
    });

    test('before opening it says when it opens today', () {
      final s = openStatus(week, tue.add(const Duration(hours: 9)))!;
      expect(s.isOpen, false);
      expect(s.label, 'Opens today at 10:00 AM');
    });

    test('after closing it points to tomorrow', () {
      final s = openStatus(week, tue.add(const Duration(hours: 21)))!;
      expect(s.label, 'Closed now · opens tomorrow at 10:00 AM');
    });

    test('a closed Sunday is skipped to Monday', () {
      final noSunday = [
        for (final h in week)
          h.weekday == 0
              ? SpaHours(
                  weekday: 0,
                  open: '10:00',
                  close: '20:00',
                  closed: true,
                )
              : h,
      ];
      final s = openStatus(noSunday, sat.add(const Duration(hours: 21)))!;
      expect(s.label, 'Closed now · opens Mon at 10:00 AM');
    });

    test('closing at midnight counts as open late', () {
      final late = everyDay('18:00', '00:00');
      final s = openStatus(late, tue.add(const Duration(hours: 23)))!;
      expect(s.isOpen, true);
      expect(s.label, 'Open now · till 12:00 AM');
    });

    test('no hours set means no status', () {
      expect(openStatus(const [], tue), isNull);
    });
  });

  test('weekRows lists Monday first and marks today', () {
    final rows = weekRows([
      ...everyDay('10:00', '20:00').where((h) => h.weekday != 0),
      const SpaHours(weekday: 0, open: '10:00', close: '20:00', closed: true),
    ], tue);
    expect(rows.map((r) => r.$1).toList(), [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ]);
    expect(rows[1].$3, true);
    expect(rows.where((r) => r.$3).length, 1);
    expect(rows.first.$2, '10:00 AM – 8:00 PM');
    expect(rows.last.$2, 'Closed');
  });

  test('sameEveryDay collapses identical hours to one line', () {
    expect(
      sameEveryDay(everyDay('10:00', '20:00')),
      'Every day · 10:00 AM – 8:00 PM',
    );
    final mixed = [
      ...everyDay('10:00', '20:00').where((h) => h.weekday != 6),
      const SpaHours(weekday: 6, open: '09:00', close: '21:00'),
    ];
    expect(sameEveryDay(mixed), isNull);
    expect(sameEveryDay(const []), isNull);
  });

  test('fullAddress adds area and city only when not already typed', () {
    expect(
      fullAddress(
        spaWith(
          addressLine: '1st Floor, Arera Colony, Bhopal',
          area: 'Arera Colony',
          city: 'Bhopal',
        ),
      ),
      '1st Floor, Arera Colony, Bhopal',
    );
    expect(
      fullAddress(
        spaWith(addressLine: 'Shop 4', area: 'Palasia', city: 'Indore'),
      ),
      'Shop 4, Palasia, Indore',
    );
    expect(
      fullAddress(spaWith(area: 'Arera', city: 'Bhopal')),
      'Arera, Bhopal',
    );
    expect(fullAddress(spaWith()), '');
  });
}
