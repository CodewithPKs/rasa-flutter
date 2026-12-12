import '../localized_strings.dart';

/// Words only the website shows: what lives in the phone app, and the way
/// to get it. In English and Hinglish.
class WebStrings extends LocalizedStrings {
  const WebStrings(super.language);

  /// The brand, beside the mark on a big screen. Never translated.
  String get appName => pick(en: 'Relaxxify', hinglish: 'Relaxxify');

  String get getTheApp =>
      pick(en: 'Get the app', hinglish: 'App download karo');
  String get linkFailed =>
      pick(en: 'Couldn’t open the link', hinglish: 'Link open nahi hua');

  String get cardTitle =>
      pick(en: 'Take Relaxxify with you', hinglish: 'Relaxxify saath le chalo');
  String get cardBody => pick(
    en: 'Spa booking, stays, dating and payments live in the app.',
    hinglish: 'Spa booking, stays, dating aur payments app mein hain.',
  );
  String get scanHint => pick(
    en: 'Scan with your phone camera',
    hinglish: 'Phone ke camera se scan karo',
  );

  /// The welcome screen on a big screen, beside the sign-in.
  String get welcomeTitle => pick(
    en: "What's the plan today? 😎",
    hinglish: 'Aaj ka plan kya hai? 😎',
  );
  String get welcomeBody => pick(
    en: 'Spa days, dates, events and stays near you.',
    hinglish: 'Spa, dates, events aur stays, sab tumhare paas.',
  );

  // What lives only in the phone app, and why.

  String get spaTitle => pick(
    en: 'Spa booking lives in the app 🧖',
    hinglish: 'Spa booking app mein hai 🧖',
  );
  String get spaBody => pick(
    en: 'See the slots, pick your therapist and pay safely in the Relaxxify app.',
    hinglish:
        'Slots dekho, therapist chuno aur safely pay karo, sab Relaxxify app mein.',
  );

  String get staysTitle => pick(
    en: 'Stays are booked in the app',
    hinglish: 'Stays app se book hoti hain',
  );
  String get staysBody => pick(
    en: 'Verified hosts, ID checks and safe payment, all in the Relaxxify app.',
    hinglish:
        'Verified hosts, ID check aur safe payment, sab Relaxxify app mein.',
  );

  String get datingTitle => pick(
    en: 'Discover lives in the app 💘',
    hinglish: 'Discover app mein hai 💘',
  );
  String get datingBody => pick(
    en: "Swipe, match and chat in the app, where screenshots are blocked to keep everyone's photos safe.",
    hinglish:
        'Swipe, match aur chat app mein karo. Wahan screenshots band hain, taaki sabki photos safe rahein.',
  );

  String get chatsTitle => pick(
    en: 'Your chats are in the app',
    hinglish: 'Tumhari chats app mein hain',
  );
  String get chatsBody => pick(
    en: 'Matches and messages open only in the Relaxxify app, so nobody can screenshot them.',
    hinglish:
        'Matches aur messages sirf Relaxxify app mein khulte hain, taaki koi screenshot na le sake.',
  );

  String get verifyTitle =>
      pick(en: 'Verify in the app', hinglish: 'Verification app mein hota hai');
  String get verifyBody => pick(
    en: "The selfie and ID check need your phone's camera.",
    hinglish: 'Selfie aur ID check ke liye phone ka camera chahiye.',
  );

  String get paymentTitle =>
      pick(en: 'Pay in the app', hinglish: 'Payment app mein karo');
  String get paymentBody => pick(
    en: 'Payments happen only in the Relaxxify app, so your money stays safe.',
    hinglish:
        'Payment sirf Relaxxify app mein hoti hai, taaki tumhare paise safe rahein.',
  );

  String get contactsTitle =>
      pick(en: 'This needs your phone', hinglish: 'Iske liye phone chahiye');
  String get contactsBody => pick(
    en: "Hiding from your contacts reads your phone's address book, so it works only in the app.",
    hinglish:
        'Contacts se chhupne ke liye phone ki contact list chahiye, isliye ye sirf app mein hota hai.',
  );

  /// Under a feature that lives in the app, when there is no link to it yet.
  String get openOnPhone => pick(
    en: 'Open Relaxxify on your phone to do this.',
    hinglish: 'Ye kaam phone pe Relaxxify app mein karo.',
  );
}
