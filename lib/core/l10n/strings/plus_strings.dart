import '../localized_strings.dart';

/// Words on the Relaxxify Plus screens, in English and Hinglish.
///
/// Prices and what Plus includes are plain in both languages, with no slang.
/// Plan names and prices come from the API and are never translated.
class PlusStrings extends LocalizedStrings {
  const PlusStrings(super.language);

  /// The brand, the same in both languages.
  String get title => 'Relaxxify Plus';

  String get fromPrice => pick(
    en: 'Plus from ₹49 a month',
    hinglish: 'Plus ₹49 per month se shuru',
  );

  String get cancelAnyTime => pick(
    en: 'Cancel any time from your profile.',
    hinglish: 'Profile se kabhi bhi cancel kiya ja sakta hai.',
  );

  /// Only what Plus really changes. Seeing who liked you, Nearby, safety and
  /// verification are free for everyone.
  List<String> get perks => [
    pick(
      en: 'Unlimited likes (free: 25 a day)',
      hinglish: 'Unlimited likes (free mein: roz 25)',
    ),
    pick(
      en: '5 super likes a day (free: 1)',
      hinglish: 'Roz 5 super likes (free mein: 1)',
    ),
    pick(en: 'Rewind your last pass', hinglish: 'Last pass wapas lo'),
    pick(
      en: '10% off every spa booking',
      hinglish: 'Har spa booking pe 10% off',
    ),
  ];

  /// The number each of [perks] is about, shown large above it; empty when
  /// the perk is shown by an icon.
  List<String> get perkFigures => const ['', '5', '', '10%'];

  /// Under the number of months on a plan.
  String monthsUnit(int n) => pick(
    en: n == 1 ? 'month' : 'months',
    hinglish: n == 1 ? 'mahina' : 'mahine',
  );

  /// Under the number of days on a plan shorter than a month.
  String daysUnit(int n) => pick(en: n == 1 ? 'day' : 'days', hinglish: 'din');

  /// On a plan that costs less per month than the dearest one.
  String saving(int percent) =>
      pick(en: 'Save $percent%', hinglish: '$percent% bachao');

  /// A plan's price per month, e.g. "≈ ₹33/mo".
  String perMonth(String amount) =>
      pick(en: '≈ $amount/mo', hinglish: '≈ $amount/mahina');

  String get subscribe => pick(en: 'Subscribe', hinglish: 'Subscribe karo');

  /// The button once Plus is on.
  String get isActive =>
      pick(en: 'Plus is active', hinglish: 'Plus active hai');

  /// After paying for Plus.
  String get activated => pick(
    en: 'Plus is active. Unlimited likes unlocked.',
    hinglish: 'Plus active ho gaya. Unlimited likes unlock ho gaye.',
  );

  /// Subscribing failed and the failure has no words of its own.
  String get subscribeFailed =>
      pick(en: 'Could not subscribe', hinglish: 'Subscribe nahi ho paaya');

  /// What the payment sheet says this payment is for; [plan] is the API's
  /// plan id (monthly, quarterly, yearly).
  String paymentDescription(String plan) =>
      pick(en: 'Relaxxify Plus $plan', hinglish: 'Relaxxify Plus $plan');
}
