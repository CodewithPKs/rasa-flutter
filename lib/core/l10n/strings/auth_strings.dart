import '../localized_strings.dart';

/// Words on the sign-in (phone and OTP) screens, in English and Hinglish.
/// Sign-in, the 18+ line and the errors stay plain in both languages.
class AuthStrings extends LocalizedStrings {
  const AuthStrings(super.language);

  // ---------------------------------------------------------------- phone

  String get tagline => pick(
    en: 'Lock eyes. Catch fire. Own the night.',
    hinglish: 'Nazar mile. Aag lage. Raat apni.',
  );

  String get phoneLabel => pick(en: 'Phone number', hinglish: 'Phone number');

  String get phoneHint =>
      pick(en: 'WhatsApp number', hinglish: 'WhatsApp number');

  String get sendOtp => pick(en: 'Send OTP', hinglish: 'OTP bhejo');

  // ---------------------------------------------------------------- code

  /// [phone] comes formatted, e.g. `+919425876738`.
  String codeSentTo(String phone) => pick(
    en: 'We sent a code to $phone on WhatsApp',
    hinglish: 'WhatsApp pe code bheja hai $phone pe',
  );

  String get codeLabel =>
      pick(en: 'Verification code', hinglish: 'Verification code');

  /// The code the API echoes back in dev mode only.
  String devCode(String code) =>
      pick(en: 'Dev code: $code', hinglish: 'Dev code: $code');

  String get ageConfirm => pick(
    en: 'I confirm I am 18 years or older.',
    hinglish: 'Meri umar 18 saal ya usse zyada hai.',
  );

  String get verify =>
      pick(en: 'Verify and continue', hinglish: 'Verify kar, chalo');

  String get resend => pick(
    en: "Didn't get the code? Send it again",
    hinglish: 'Code nahi aaya? Dobara bhejo',
  );

  // ---------------------------------------------------------------- errors

  String get codeWrongOrExpired => pick(
    en: 'That code is wrong or has expired.',
    hinglish: 'Ye code galat hai ya expire ho gaya hai.',
  );

  String get codeIncomplete => pick(
    en: 'Enter all 6 digits of the code.',
    hinglish: 'Code ke poore 6 digit daalo.',
  );

  String get confirmAgeFirst => pick(
    en: 'Please confirm you are 18 or older.',
    hinglish: 'Pehle confirm karo ki tumhari umar 18 saal ya usse zyada hai.',
  );

  String get tooManyAttempts => pick(
    en: 'Too many attempts. Please wait a moment and try again.',
    hinglish: 'Bahut zyada try ho gaye. Thodi der ruko, phir dobara try karo.',
  );
}
