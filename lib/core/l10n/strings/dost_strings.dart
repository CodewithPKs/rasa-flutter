import '../localized_strings.dart';

/// Words on the Relaxxify Dost screens: home card, consent, persona picker and
/// chat, in English and Hinglish.
///
/// Not here, because they are data: persona names, vibes and greetings (the
/// server sends them in the app language) and Dost's replies. The consent
/// points, the crisis card, the report sheet and the helpline lines stay
/// plain in both languages, with no slang: someone may be struggling when
/// they read them.
class DostStrings extends LocalizedStrings {
  const DostStrings(super.language);

  /// The feature's name; a brand, the same in both languages.
  String get name => 'Relaxxify Dost';

  /// Under the persona's name for as long as a chat is open.
  String get aiLabel =>
      pick(en: 'AI, not a person', hinglish: 'AI hai, insaan nahi');

  // Home card

  String get homeTitle => pick(
    en: 'Feeling lonely? Talk it out',
    hinglish: 'Akela feel ho raha hai?',
  );

  String get homeSubtitle => pick(
    en: 'Chat with Dost — private, 24×7',
    hinglish: 'Dost se baat karo — private, 24×7',
  );

  // Consent, before the first chat

  String get consentTitle => pick(en: 'Meet Dost', hinglish: 'Dost se milo');

  String get consentIntro => pick(
    en: 'Before you start, here’s what to know:',
    hinglish: 'Baat shuru karne se pehle ye jaan lo:',
  );

  String get consentIsAi => pick(
    en: 'Dost is an AI, not a person',
    hinglish: 'Dost ek AI hai, insaan nahi',
  );

  String get consentChatsOnPhone => pick(
    en: 'Your chats are saved only on your phone',
    hinglish: 'Chats sirf tumhare phone pe save hoti hain',
  );

  /// Names the AI provider the messages go to.
  String get consentSentToProvider => pick(
    en: 'To write replies, your messages are sent to Sarvam AI (India)',
    hinglish: 'Reply ke liye messages Sarvam AI (India) ko jaate hain',
  );

  String get consentNotTherapy => pick(
    en:
        'It’s not a therapist — if things get hard, call Tele-MANAS 14416 '
        '(free, 24×7)',
    hinglish:
        'Ye therapist nahi hai — mushkil mein Tele-MANAS 14416 (free, 24×7)',
  );

  String get consentAdultsOnly => pick(en: '18+ only', hinglish: 'Sirf 18+');

  /// The button that accepts; the person says it, so the Hinglish doesn't
  /// assume their gender ("samajh liya", not "samajh gaya").
  String get consentAccept =>
      pick(en: 'Got it, let’s go', hinglish: 'Samajh liya, chalo');

  // Persona picker

  String get pickerTitle => pick(
    en: 'Who do you want to talk to?',
    hinglish: 'Kisse baat karni hai?',
  );

  String get pickerNote => pick(
    en: 'They’re all AI, not people · chats stay only on your phone',
    hinglish: 'Sab AI dost hain, insaan nahi · chats sirf tumhare phone pe',
  );

  String get noPersonas =>
      pick(en: 'No one’s free right now', hinglish: 'Abhi koi dost free nahi');

  String get noPersonasHint =>
      pick(en: 'Come back in a bit.', hinglish: 'Thodi der baad aana.');

  // Chat

  /// The tag on every way in to Dost, the same in both languages.
  String get aiTag => 'AI';

  String get chatOptions =>
      pick(en: 'Chat options', hinglish: 'Chat ke options');

  String get clearChat => pick(en: 'Clear chat', hinglish: 'Chat clear karo');

  /// Back to the persona picker.
  String get switchDost => pick(en: 'Switch Dost', hinglish: 'Dost badlo');

  String get clearChatQuestion =>
      pick(en: 'Clear this chat?', hinglish: 'Chat clear karein?');

  /// [name] is the persona's.
  String clearChatWarning(String name) => pick(
    en:
        'Everything in your chat with $name will be deleted from this phone. '
        'You can’t get it back.',
    hinglish:
        '$name ke saath saari baatein is phone se delete ho jayengi. Ye wapas '
        'nahi aayengi.',
  );

  String get clearChatConfirm =>
      pick(en: 'Yes, clear it', hinglish: 'Haan, clear karo');

  /// Above the chat, every time it opens.
  String get privacyNote => pick(
    en: 'It’s an AI, not a person · Chat stays only on this phone, for 7 days',
    hinglish: 'AI hai, insaan nahi · Chat sirf is phone pe, 7 din tak',
  );

  /// While [name] (the persona) writes. The same in both languages, the way
  /// chat apps say it.
  String typing(String name) => '$name typing…';

  String get inputHint => pick(en: 'Say anything…', hinglish: 'Kuch bhi bolo…');

  /// The input once nothing more can be sent today.
  String get inputHintLocked =>
      pick(en: 'That’s it for today 🌙', hinglish: 'Aaj ke liye bas 🌙');

  String get send => pick(en: 'Send', hinglish: 'Bhejo');

  /// After a reply was reported.
  String get reported => pick(
    en: 'Thanks, the team will take a look',
    hinglish: 'Thanks, team dekhegi',
  );

  String get reportFailed => pick(
    en: 'The report didn’t go through. Please try again.',
    hinglish: 'Report nahi ho paaya. Dobara try karo.',
  );

  /// The dialer would not open for [number].
  String dialerDidNotOpen(String number) => pick(
    en: 'Couldn’t open the dialer. Call $number from your phone.',
    hinglish: 'Dialer nahi khul paaya. Apne phone se $number pe call karo.',
  );

  // Crisis card, under a reply the server flagged

  /// The Hinglish doesn't assume the person's gender ("akele" as an adverb,
  /// not "tum akele/akeli ho").
  String get crisisTitle => pick(
    en: 'You don’t have to face this alone',
    hinglish: 'Tumhe ye akele nahi jhelna hai',
  );

  String get crisisBody => pick(
    en:
        'Talk to someone now. Tele-MANAS is free, 24×7. If you’re in danger, '
        'call 112.',
    hinglish:
        'Abhi kisi se baat karo. Tele-MANAS free hai, 24×7. Khatre mein ho to '
        '112 pe call karo.',
  );

  String get callTeleManas => pick(
    en: 'Call Tele-MANAS 14416',
    hinglish: 'Tele-MANAS 14416 pe call karo',
  );

  String get call112 => pick(en: 'Call 112', hinglish: '112 pe call karo');

  // Lock banner, when nothing more can be sent

  /// For free members at the daily limit.
  String get plusMoreMessages => pick(
    en: 'Relaxxify Plus gets you 100 messages a day',
    hinglish: 'Relaxxify Plus me 100 messages/day',
  );

  /// Help is never limited.
  String get limitHelpline => pick(
    en: 'Having a hard time? Tele-MANAS 14416 (free, 24×7)',
    hinglish: 'Mushkil mein ho? Tele-MANAS 14416 (free, 24×7)',
  );

  // Report sheet (long-press on a reply)

  String get reportTitle =>
      pick(en: 'Did something seem wrong?', hinglish: 'Kuch galat laga?');

  String get reportThisReply =>
      pick(en: 'Report this reply', hinglish: 'Is reply ko report karo');

  /// What leaves the phone: the reply and up to [count] messages before it.
  String reportNote(int count) => pick(
    en:
        'This reply and up to $count messages before it go to Relaxxify’s team. '
        'Nothing else from your chats leaves your phone.',
    hinglish:
        'Ye reply aur usse pehle ke $count tak messages Relaxxify ki team ko jaate '
        'hain. Tumhari chats ka aur kuch bhi phone se bahar nahi jaata.',
  );

  // Why a message didn't go. The server's own words are shown instead when
  // it sent some (`dostFailureMessage`).

  /// Today's messages are used up.
  String get limitReached => pick(
    en: 'That’s all your messages for today. They reset at midnight 🌙',
    hinglish: 'Aaj ke messages ho gaye — raat 12 baje reset honge 🌙',
  );

  /// Dost is resting or the AI is busy; the same message can go again.
  String get busy => pick(
    en: 'Can’t reach Dost right now. Try again in a bit.',
    hinglish: 'Dost se abhi baat nahi ho pa rahi — thodi der mein try karo',
  );

  /// Dost is switched off on the server.
  String get switchedOff =>
      pick(en: 'Dost is off right now', hinglish: 'Dost abhi band hai');

  /// The message couldn't go: no internet.
  String get offline => pick(
    en: 'No internet 📶 — check your connection and send it again',
    hinglish: 'Net nahi mil raha 📶 — connection check karke dobara bhejo',
  );

  /// Any other reason a message didn't go.
  String get sendFailed => pick(
    en: 'Oops, something broke 😅 — try again',
    hinglish: 'Arre yaar, kuch gadbad 😅 — dobara try karo',
  );
}
