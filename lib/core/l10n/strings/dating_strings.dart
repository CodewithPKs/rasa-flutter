import '../localized_strings.dart';

/// Words on the dating screens: Discover, likes, matches and chat, in English
/// and Hinglish. Report, block and safety lines stay plain in both languages.
class DatingStrings extends LocalizedStrings {
  const DatingStrings(super.language);

  // ---------------------------------------------------------------- Discover

  String get discoverTitle => pick(en: 'Discover 💘', hinglish: 'Discover 💘');

  String get cityFirst => pick(
    en: 'People in this city show up first',
    hinglish: 'Is city ke log pehle dikhenge',
  );

  String get deckErrorTitle =>
      pick(en: 'Something broke 😵', hinglish: 'Kuch gadbad ho gayi 😵');

  String get deckErrorHint => pick(
    en: 'Check your internet and try again.',
    hinglish: 'Net check kar aur dobara try kar.',
  );

  String get deckEmptyTitle =>
      pick(en: "You've seen everyone 🫣", hinglish: 'Sab dekh liya tune 🫣');

  String get deckEmptyHint => pick(
    en: 'New people join every day — come back in a bit, or try another city 👀',
    hinglish:
        'Naye log roz judte hain — thodi der baad aa, ya city badal ke dekh 👀',
  );

  String get refresh => pick(en: 'Refresh', hinglish: 'Refresh karo');

  /// On a card whose owner hides photos until a match.
  String photosAfterMatch(String name) => pick(
    en: "$name's photos after a match",
    hinglish: '$name ki photos match ke baad',
  );

  String get selfieVerified => pick(
    en: 'Selfie verified by Rasa',
    hinglish: 'Rasa ne selfie verify ki hai',
  );

  /// The action on the "today's limit" sheet.
  String get seePlus => pick(en: 'See Rasa Plus', hinglish: 'Rasa Plus dekho');

  // ------------------------------------------------------- report / block

  String get reportOrBlock =>
      pick(en: 'Report or block', hinglish: 'Report ya block karo');

  String get reported => pick(
    en: 'Reported. A person at Rasa will review it.',
    hinglish: 'Report ho gaya. Rasa ki team ka ek insaan ise review karega.',
  );

  String blocked(String name) =>
      pick(en: '$name is blocked.', hinglish: '$name ko block kar diya hai.');

  // --------------------------------------------------------- profile gate

  String get gateTitle => pick(
    en: 'Complete your profile first',
    hinglish: 'Pehle apna profile complete kar',
  );

  String get gateBody => pick(
    en:
        'Only complete profiles show up on Discover — so everyone meets real '
        'people, no fakes. Show yourself, then others show up too 😌',
    hinglish:
        'Discover pe sirf complete profiles dikhte hain — taaki sabko real log '
        'milein, no fakes. Khud ko dikhao, tabhi doosre dikhenge 😌',
  );

  String get gateMissing =>
      pick(en: 'JUST THIS LEFT', hinglish: 'BAS YE BAAKI HAI');

  String get gateAction =>
      pick(en: 'Complete your profile ✨', hinglish: 'Profile complete kar ✨');

  String get gateTime => pick(
    en: 'Takes 2 mins, promise 🤞',
    hinglish: '2 min lagenge, promise 🤞',
  );

  // ---------------------------------------------------------------- match

  String get matchTitle =>
      pick(en: "It's a match! 💛", hinglish: 'Jodi ban gayi! 💛');

  String matchBody(String name) => pick(
    en: '$name likes you too. Send the first message!',
    hinglish: '$name ko bhi aap pasand ho. Pehla message aap bhejo!',
  );

  String get sendMessage =>
      pick(en: 'Send a message', hinglish: 'Message bhejo');

  String get keepLooking => pick(en: 'Keep looking', hinglish: 'Aur dekho');

  // ---------------------------------------------------------------- chats

  String get chatsTitle => pick(en: 'Chats', hinglish: 'Chats');

  String get chatsLoadFailed => pick(
    en: "Couldn't load your chats",
    hinglish: 'Chats load nahi ho paaye',
  );

  /// A like back that didn't go through.
  String get couldNotSend =>
      pick(en: "Couldn't send", hinglish: 'Send nahi hua');

  String get noMatchesYet => pick(
    en: 'No matches yet. Keep swiping on Discover 💘',
    hinglish: 'Abhi koi match nahi. Discover pe swipe karte raho 💘',
  );

  String get newMatches => pick(en: 'NEW MATCHES', hinglish: 'NAYE MATCHES');

  String get noConversationsYet => pick(
    en: 'No conversations yet.',
    hinglish: 'Abhi tak koi baat shuru nahi hui.',
  );

  /// A chat whose match is no longer in the list.
  String get chatFallbackName => pick(en: 'Chat', hinglish: 'Chat');

  String get sayHi => pick(en: 'Say hi 👋', hinglish: 'Hi bolo 👋');

  /// The badge on a chat with unread messages.
  String get newBadge => pick(en: 'New', hinglish: 'Naya');

  String likesYou(int count) =>
      pick(en: 'LIKES YOU 💌  $count', hinglish: 'TUJHE LIKE KIYA 💌  $count');

  String photosOnlyAfterMatch(String name) => pick(
    en: '$name shows photos only after a match.',
    hinglish: '$name ki photos sirf match ke baad dikhti hain.',
  );

  String get pass => pick(en: 'Pass', hinglish: 'Pass');

  String get likeBack =>
      pick(en: 'Like back 💘', hinglish: 'Wapas like karo 💘');

  // ---------------------------------------------------------------- chat

  String get firstMeetTip => pick(
    en: 'You matched today · Meet in a public place the first time',
    hinglish: 'Aaj match hua · Pehli baar public place pe milo',
  );

  String get messageHint => pick(en: 'Message', hinglish: 'Message likho');
}
