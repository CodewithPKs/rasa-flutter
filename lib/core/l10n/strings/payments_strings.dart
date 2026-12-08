import '../localized_strings.dart';

/// Words on the payment and checkout flow, in English and Hinglish.
///
/// Money words are plain and clear in both languages, with no slang or
/// jokes. Amounts come from the server and are never translated.
class PaymentsStrings extends LocalizedStrings {
  const PaymentsStrings(super.language);

  /// The payment sheet was closed without paying.
  String get cancelled =>
      pick(en: 'Payment cancelled.', hinglish: 'Payment cancel ho gaya.');

  /// The payment was declined or failed inside the payment sheet.
  String get failed => pick(
    en: 'Payment didn’t go through. Please try again.',
    hinglish: 'Payment nahi ho paaya. Please dobara try karo.',
  );

  /// The checkout could not be opened.
  String get notStarted => pick(
    en: 'Payment couldn’t start.',
    hinglish: 'Payment shuru nahi ho paaya.',
  );

  /// The payment could not be confirmed with Relaxxify.
  String get notVerified => pick(
    en: 'Payment couldn’t be verified.',
    hinglish: 'Payment verify nahi ho paaya.',
  );

  /// A booking, payment or cancellation failed and the server sent no words.
  String get somethingWentWrong => pick(
    en: 'Something went wrong. Please try again.',
    hinglish: 'Kuch galat ho gaya. Please dobara try karo.',
  );
}
