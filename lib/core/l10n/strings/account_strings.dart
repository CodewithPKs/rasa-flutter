import '../localized_strings.dart';

/// Words for deleting the account and for the legal links, in English and
/// Hinglish. Plain in both languages, with no slang.
class AccountStrings extends LocalizedStrings {
  const AccountStrings(super.language);

  // ── Profile tab and sign-in ────────────────────────────────────────────

  String get group => pick(en: 'Account', hinglish: 'Account');

  String get privacyPolicy =>
      pick(en: 'Privacy policy', hinglish: 'Privacy policy');

  String get privacyPolicyHint => pick(
    en: 'What we collect and why',
    hinglish: 'Hum kya data lete hain aur kyun',
  );

  String get terms => pick(en: 'Terms of use', hinglish: 'Terms of use');

  String get termsHint => pick(
    en: 'Rules, cancellations and refunds',
    hinglish: 'Rules, cancellation aur refund',
  );

  /// Above the two links on the sign-in page.
  String get agreeNote => pick(
    en: 'By continuing you agree to our',
    hinglish: 'Aage badhne ka matlab tum inse agree karte ho',
  );

  String get linkFailed =>
      pick(en: 'Couldn’t open the page', hinglish: 'Page open nahi hua');

  // ── Delete account ─────────────────────────────────────────────────────

  /// The public deletion page says "Profile → Delete account", so both
  /// languages keep those words.
  String get deleteTitle =>
      pick(en: 'Delete account', hinglish: 'Delete account');

  String get deleteHint => pick(
    en: 'Remove your profile, chats and photos for good',
    hinglish: 'Profile, chats aur photos hamesha ke liye hatao',
  );

  String get deleteIntroTitle =>
      pick(en: 'This is permanent', hinglish: 'Ye permanent hai');

  String get deleteIntro => pick(
    en:
        'Your account closes straight away and can’t be brought back. You can '
        'sign up again later, but you’ll start from zero.',
    hinglish:
        'Account turant band ho jayega aur wapas nahi aayega. Baad mein phir '
        'se sign up kar sakte ho, par sab zero se shuru hoga.',
  );

  String get deletedHeading =>
      pick(en: 'What is deleted', hinglish: 'Kya delete hoga');

  String get deletedProfile => pick(
    en: 'Your profile and photos',
    hinglish: 'Tumhari profile aur photos',
  );

  String get deletedChats => pick(
    en: 'Likes, matches and chats, for both of you',
    hinglish: 'Likes, matches aur chats, dono taraf se',
  );

  String get deletedChecks => pick(
    en: 'Verification, trusted contacts and any home you listed',
    hinglish: 'Verification, trusted contacts aur list kiya hua ghar',
  );

  String get lostPlus => pick(
    en: 'The rest of your Relaxxify Plus, with no refund',
    hinglish: 'Bacha hua Relaxxify Plus, refund nahi milega',
  );

  String lostTickets(int n) => pick(
    en: n == 1
        ? '1 upcoming event ticket, with no refund'
        : '$n upcoming event tickets, with no refund',
    hinglish: '$n aane wale event ticket, refund nahi milega',
  );

  String get keptHeading =>
      pick(en: 'What we have to keep', hinglish: 'Kya rakhna zaroori hai');

  String get kept => pick(
    en:
        'Indian rules ask us to keep your phone number, name and sign-up date '
        'for 180 days. Booking and payment records stay for tax, without your '
        'name, number or address. Your ratings and reviews stay without your '
        'name. Safety reports stay too, and anyone who blocked you stays '
        'hidden from your number.',
    hinglish:
        'Indian rules ke hisaab se phone number, naam aur sign-up date 180 din '
        'rakhni hoti hai. Booking aur payment records tax ke liye rehte hain, '
        'bina naam, number ya address ke. Ratings aur reviews bina naam ke '
        'rehte hain. Safety reports bhi rehti hain, aur jisne tumhe block '
        'kiya, wo tumhare number se hidden rahega.',
  );

  String get understand => pick(
    en: 'I understand this can’t be undone',
    hinglish: 'Mujhe pata hai, ye wapas nahi hoga',
  );

  String get deleteButton =>
      pick(en: 'Delete my account', hinglish: 'Mera account delete karo');

  String get blockedTitle =>
      pick(en: 'Finish these first', hinglish: 'Pehle ye poora karo');

  String get blockedBody => pick(
    en:
        'Someone else or your own money depends on these. Once they’re done '
        'or cancelled, you can delete your account.',
    hinglish:
        'In pe kisi aur ka plan ya tumhara paisa atka hai. Poora ya cancel '
        'hone ke baad account delete kar sakte ho.',
  );

  String get blockerBusiness => pick(
    en: 'Your number runs a business account. Ask our team to close it.',
    hinglish:
        'Tumhare number pe business account hai. Use band karne ke liye '
        'hamari team se bolo.',
  );
  String get blockerSpa =>
      pick(en: 'An upcoming spa booking', hinglish: 'Aane wali spa booking');
  String get blockerTrips =>
      pick(en: 'An upcoming stay', hinglish: 'Aane wala stay');
  String get blockerHosting => pick(
    en: 'Guests booked at your home',
    hinglish: 'Tumhare ghar pe guests ki booking',
  );
  String get blockerPayouts => pick(
    en: 'A host payout we still owe you',
    hinglish: 'Host payout jo tumhe milna baaki hai',
  );
  String get blockerEvents => pick(
    en: 'Your upcoming event with tickets sold',
    hinglish: 'Tumhara event jiske tickets bik chuke hain',
  );

  String get checkAgain => pick(en: 'Check again', hinglish: 'Phir check karo');

  String get deletedNotice => pick(
    en: 'Your account is deleted. Take care.',
    hinglish: 'Account delete ho gaya. Apna khayal rakhna.',
  );
}
