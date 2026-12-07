import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/features/spa/domain/utils/spa_info.dart';
import 'package:rasa/features/spa/presentation/utils/spa_hours_words.dart';

void main() {
  group('in words', () {
    final en = AppStrings.english.spa;
    final hi = AppStrings.hinglish.spa;

    test('the status reads the same as before in English', () {
      expect(
        openStatusText(const OpenStatus(OpenState.open, time: '20:00'), en),
        'Open now · till 8:00 PM',
      );
      expect(
        openStatusText(
          const OpenStatus(OpenState.opensToday, time: '10:00'),
          en,
        ),
        'Opens today at 10:00 AM',
      );
      expect(
        openStatusText(
          const OpenStatus(OpenState.opensTomorrow, time: '10:00'),
          en,
        ),
        'Closed now · opens tomorrow at 10:00 AM',
      );
      expect(
        openStatusText(
          const OpenStatus(OpenState.opensLater, time: '10:00', weekday: 1),
          en,
        ),
        'Closed now · opens Mon at 10:00 AM',
      );
      expect(openStatusText(const OpenStatus(OpenState.closed), en), 'Closed');
    });

    test('the status in Hinglish', () {
      expect(
        openStatusText(const OpenStatus(OpenState.open, time: '20:00'), hi),
        'Abhi khula hai · 8:00 PM tak',
      );
      expect(
        openStatusText(
          const OpenStatus(OpenState.opensLater, time: '10:00', weekday: 0),
          hi,
        ),
        'Abhi band hai · Sun ko 10:00 AM pe khulega',
      );
    });

    test('hours and day names', () {
      expect(
        hoursText((open: '10:00', close: '20:00'), en),
        '10:00 AM – 8:00 PM',
      );
      expect(hoursText(null, en), 'Closed');
      expect(hoursText(null, hi), 'Band');
      expect(
        [for (var d = 0; d < 7; d++) apiWeekdayShort(d)],
        ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      );
    });
  });
}
