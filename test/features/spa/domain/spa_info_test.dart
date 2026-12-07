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
      expect(s, const OpenStatus(OpenState.open, time: '20:00'));
    });

    test('before opening it says when it opens today', () {
      final s = openStatus(week, tue.add(const Duration(hours: 9)))!;
      expect(s.isOpen, false);
      expect(s, const OpenStatus(OpenState.opensToday, time: '10:00'));
    });

    test('after closing it points to tomorrow', () {
      final s = openStatus(week, tue.add(const Duration(hours: 21)))!;
      expect(s, const OpenStatus(OpenState.opensTomorrow, time: '10:00'));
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
      expect(
        s,
        const OpenStatus(OpenState.opensLater, time: '10:00', weekday: 1),
      );
    });

    test('closing at midnight counts as open late', () {
      final late = everyDay('18:00', '00:00');
      final s = openStatus(late, tue.add(const Duration(hours: 23)))!;
      expect(s.isOpen, true);
      expect(s, const OpenStatus(OpenState.open, time: '00:00'));
    });

    test('closed all week says so', () {
      final shut = [
        for (final h in week)
          SpaHours(
            weekday: h.weekday,
            open: '10:00',
            close: '20:00',
            closed: true,
          ),
      ];
      expect(openStatus(shut, tue), const OpenStatus(OpenState.closed));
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
    // The API's weekdays: 1 = Monday … 0 = Sunday.
    expect(rows.map((r) => r.weekday).toList(), [1, 2, 3, 4, 5, 6, 0]);
    expect(rows[1].isToday, true);
    expect(rows.where((r) => r.isToday).length, 1);
    expect(rows.first.hours, (open: '10:00', close: '20:00'));
    expect(rows.last.hours, isNull);
  });

  test('sameEveryDay collapses identical hours to one line', () {
    expect(sameEveryDay(everyDay('10:00', '20:00')), (
      open: '10:00',
      close: '20:00',
    ));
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
