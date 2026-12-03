import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/utils/dost_chat_rules.dart';

void main() {
  group('dostBubbles (the server’s rule)', () {
    test('splits on any run of line breaks, trimmed', () {
      expect(dostBubbles('Hey!\n\n  Kya hua?  \n'), ['Hey!', 'Kya hua?']);
      expect(dostBubbles('a\r\nb'), ['a', 'b']);
    });

    test('one line stays one bubble', () {
      expect(dostBubbles('  Bas aise hi 🙂 '), ['Bas aise hi 🙂']);
    });

    test('at most three: the rest joins the third with spaces', () {
      expect(dostBubbles('a\nb\nc\nd\n\ne'), ['a', 'b', 'c d e']);
    });

    test('nothing but breaks gives one empty bubble, like the server', () {
      expect(dostBubbles('\n\n'), ['']);
    });

    test('a reply message splits; the person’s own text never does', () {
      final reply = DostMessage(
        role: DostRole.assistant,
        text: 'Haan\nBolo',
        at: DateTime(2026, 12, 3),
      );
      final mine = DostMessage(
        role: DostRole.user,
        text: 'Haan\nBolo',
        at: DateTime(2026, 12, 3),
      );
      expect(reply.bubbles, ['Haan', 'Bolo']);
      expect(mine.bubbles, ['Haan\nBolo']);
    });
  });

  group('dostTypingPause', () {
    test('500 ms plus 15 ms a character', () {
      expect(dostTypingPause(''), const Duration(milliseconds: 500));
      expect(dostTypingPause('abcd'), const Duration(milliseconds: 560));
      expect(dostTypingPause('x' * 73), const Duration(milliseconds: 1595));
    });

    test('never more than 1.6 s', () {
      expect(dostTypingPause('x' * 74), const Duration(milliseconds: 1600));
      expect(dostTypingPause('x' * 500), const Duration(milliseconds: 1600));
    });
  });

  group('dostReportWindow', () {
    final turns = [for (var i = 0; i < 10; i++) i];

    test('the reply and up to 5 turns before it', () {
      expect(dostReportWindow(turns, 7), [2, 3, 4, 5, 6, 7]);
      expect(dostReportWindow(turns, 2), [0, 1, 2]);
      expect(dostReportWindow(turns, 0), [0]);
    });

    test('an index outside the chat sends nothing', () {
      expect(dostReportWindow(turns, -1), isEmpty);
      expect(dostReportWindow(turns, 10), isEmpty);
    });
  });
}
