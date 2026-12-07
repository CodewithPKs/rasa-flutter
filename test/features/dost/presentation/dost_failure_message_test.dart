import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/features/dost/domain/failures/dost_failures.dart';
import 'package:rasa/features/dost/presentation/chat/utils/dost_failure_message.dart';

void main() {
  final en = AppStrings.english;
  final hi = AppStrings.hinglish;

  group('dostFailureMessage', () {
    test('Dost’s refusals show the server’s words as they are', () {
      for (final words in [en, hi]) {
        expect(
          dostFailureMessage(
            DostLimitFailure(
              message:
                  'That’s all 20 messages for today. They reset at midnight 🌙',
            ),
            words,
          ),
          'That’s all 20 messages for today. They reset at midnight 🌙',
        );
        expect(
          dostFailureMessage(
            DostBusyFailure(
              message:
                  'Dost abhi thoda aaram kar raha hai — thodi der baad try karo',
            ),
            words,
          ),
          'Dost abhi thoda aaram kar raha hai — thodi der baad try karo',
        );
        expect(
          dostFailureMessage(
            DostOffFailure(message: 'Dost is off right now'),
            words,
          ),
          'Dost is off right now',
        );
      }
    });

    test('without the server’s words, the app’s own in the app language', () {
      for (final words in [en, hi]) {
        expect(
          dostFailureMessage(DostLimitFailure(), words),
          words.dost.limitReached,
        );
        expect(
          dostFailureMessage(DostBusyFailure(message: '  '), words),
          words.dost.busy,
        );
        expect(
          dostFailureMessage(DostOffFailure(), words),
          words.dost.switchedOff,
        );
      }
      expect(en.dost.limitReached, isNot(hi.dost.limitReached));
    });

    test('no internet, or anything else: the app’s words, never raw', () {
      for (final words in [en, hi]) {
        expect(dostFailureMessage(NetworkFailure(), words), words.dost.offline);
        expect(
          dostFailureMessage(
            ServerFailure(
              errorCode: 'ThrottlerException',
              message: 'ThrottlerException: Too Many Requests',
            ),
            words,
          ),
          words.dost.sendFailed,
        );
      }
    });
  });

  group('words', () {
    test('Hinglish keeps the app’s words', () {
      final dost = hi.dost;
      expect(dost.homeTitle, 'Akela feel ho raha hai? 💬');
      expect(dost.pickerTitle, 'Kisse baat karni hai?');
      expect(
        dost.privacyNote,
        '🔒 AI hai, insaan nahi · Chat sirf is phone pe, 7 din tak',
      );
      expect(
        dost.limitReached,
        'Aaj ke messages ho gaye — raat 12 baje reset honge 🌙',
      );
      expect(
        dost.busy,
        'Dost se abhi baat nahi ho pa rahi — thodi der mein try karo',
      );
      expect(dost.switchedOff, 'Dost abhi band hai');
      expect(
        dost.offline,
        'Net nahi mil raha 📶 — connection check karke dobara bhejo',
      );
      expect(dost.sendFailed, 'Arre yaar, kuch gadbad 😅 — dobara try karo');
    });

    test('consent and helplines keep the provider and the numbers', () {
      for (final dost in [en.dost, hi.dost]) {
        expect(dost.consentSentToProvider, contains('Sarvam AI (India)'));
        expect(dost.consentNotTherapy, contains('Tele-MANAS 14416'));
        expect(dost.callTeleManas, contains('Tele-MANAS 14416'));
        expect(dost.call112, contains('112'));
        expect(dost.crisisBody, contains('112'));
        expect(dost.limitHelpline, contains('Tele-MANAS 14416'));
      }
    });

    test('the report note says how many messages go with it', () {
      expect(en.dost.reportNote(5), contains('up to 5 messages'));
      expect(hi.dost.reportNote(5), contains('5 tak messages'));
    });
  });
}
