import '../localized_strings.dart';

/// Words on the dating screens: Discover, likes, matches and chat, in English
/// and Hinglish. Report, block and safety lines stay plain in both languages.
class DatingStrings extends LocalizedStrings {
  const DatingStrings(super.language);

  // ---------------------------------------------------------------- Discover

  String get discoverTitle => pick(en: 'Discover', hinglish: 'Discover');

  String get cityFirst => pick(
    en: 'People in this city show up first',
    hinglish: 'Is city ke log pehle dikhenge',
  );

  String get deckErrorTitle =>
      pick(en: 'Something broke', hinglish: 'Kuch gadbad ho gayi');

  String get deckErrorHint => pick(
    en: 'Check your internet and try again.',
    hinglish: 'Net check kar aur dobara try kar.',
  );

  String get deckEmptyTitle =>
      pick(en: "You've seen everyone", hinglish: 'Sab dekh liya tune');

  String get deckEmptyHint => pick(
    en: 'New people join every day — come back in a bit, or try another city.',
    hinglish:
        'Naye log roz judte hain — thodi der baad aa, ya city badal ke dekh.',
  );

  String get refresh => pick(en: 'Refresh', hinglish: 'Refresh karo');

  String get like => pick(en: 'Like', hinglish: 'Like karo');

  String get superLike => pick(en: 'Super like', hinglish: 'Super like karo');

  /// Brings the last person back.
  String get rewind => pick(en: 'Go back one', hinglish: 'Pichla wapas lao');

  String viewProfile(String name) =>
      pick(en: "Open $name's profile", hinglish: '$name ka profile kholo');

  String get about => pick(en: 'About', hinglish: 'Thoda apne baare mein');

  String get interests => pick(en: 'Into', hinglish: 'Pasand');

  /// On a card whose owner hides photos until a match.
  String photosAfterMatch(String name) => pick(
    en: "$name's photos after a match",
    hinglish: '$name ki photos match ke baad',
  );

  String get selfieVerified => pick(
    en: 'Selfie verified by Relaxxify',
    hinglish: 'Relaxxify ne selfie verify ki hai',
  );

  /// The action on the "today's limit" sheet.
  String get seePlus =>
      pick(en: 'See Relaxxify Plus', hinglish: 'Relaxxify Plus dekho');

  // ------------------------------------------------------- report / block

  String get reportOrBlock =>
      pick(en: 'Report or block', hinglish: 'Report ya block karo');

  String get reported => pick(
    en: 'Reported. A person at Relaxxify will review it.',
    hinglish:
        'Report ho gaya. Relaxxify ki team ka ek insaan ise review karega.',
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
        'people, no fakes. Show yourself, then others show up too.',
    hinglish:
        'Discover pe sirf complete profiles dikhte hain — taaki sabko real log '
        'milein, no fakes. Khud ko dikhao, tabhi doosre dikhenge.',
  );

  String get gateMissing =>
      pick(en: 'Just this left', hinglish: 'Bas ye baaki hai');

  String get gateAction =>
      pick(en: 'Complete your profile', hinglish: 'Profile complete kar');

  String get gateTime =>
      pick(en: 'Takes 2 mins, promise', hinglish: '2 min lagenge, promise');

  // ---------------------------------------------------------------- match

  String get matchTitle => pick(en: "It's a match", hinglish: 'Jodi ban gayi');

  String matchBody(String name) => pick(
    en: "The fire's mutual. $name is into you too.",
    hinglish: 'Aag dono taraf hai. $name ko bhi tum pasand ho.',
  );

  String get sayHello =>
      pick(en: 'Make a move', hinglish: 'Pehla message bhejo');

  String get keepLooking => pick(en: 'Keep looking', hinglish: 'Aur dekho');

  // ---------------------------------------------------------------- chats

  String get chatsTitle => pick(en: 'Messages', hinglish: 'Messages');

  String get chatsLoadFailed => pick(
    en: "Couldn't load your chats",
    hinglish: 'Chats load nahi ho paaye',
  );

  /// A like back that didn't go through.
  String get couldNotSend =>
      pick(en: "Couldn't send", hinglish: 'Send nahi hua');

  String get noMatchesYet =>
      pick(en: 'No matches yet', hinglish: 'Abhi koi match nahi');

  String get noMatchesHint => pick(
    en: 'When you and someone on Discover like each other, you can talk here.',
    hinglish:
        'Jab Discover pe tum aur koi ek doosre ko like karoge, baat yahin hogi.',
  );

  /// The way from an empty inbox to Discover.
  String get openDiscover =>
      pick(en: 'Open Discover', hinglish: 'Discover kholo');

  String get searchChats =>
      pick(en: 'Search by name', hinglish: 'Naam se search karo');

  String get nobodyByThatName =>
      pick(en: 'No one by that name', hinglish: 'Is naam ka koi nahi');

  String get newMatches => pick(en: 'New matches', hinglish: 'Naye matches');

  String get noConversationsYet => pick(
    en: 'No conversations yet.',
    hinglish: 'Abhi tak koi baat shuru nahi hui.',
  );

  /// A chat whose match is no longer in the list.
  String get chatFallbackName => pick(en: 'Chat', hinglish: 'Chat');

  String get sayHi => pick(en: 'Say hi', hinglish: 'Hi bolo');

  /// What a screen reader says for a chat's unread badge.
  String unreadMessages(int count) => pick(
    en: '$count unread message${count == 1 ? '' : 's'}',
    hinglish: '$count naye messages',
  );

  String likesYou(int count) =>
      pick(en: 'Likes you · $count', hinglish: 'Tujhe like kiya · $count');

  /// What a screen reader adds to someone who sent a super like.
  String superLikedYou(String name) => pick(
    en: '$name sent you a super like',
    hinglish: '$name ne super like bheja hai',
  );

  String photosOnlyAfterMatch(String name) => pick(
    en: '$name shows photos only after a match.',
    hinglish: '$name ki photos sirf match ke baad dikhti hain.',
  );

  String get pass => pick(en: 'Pass', hinglish: 'Pass');

  String get likeBack => pick(en: 'Like back', hinglish: 'Wapas like karo');

  // ---------------------------------------------------------------- chat

  String get firstMeetTip => pick(
    en: 'You matched · Meet in a public place the first time',
    hinglish: 'Match ho gaya · Pehli baar public place pe milo',
  );

  /// Above the questions in a chat nobody has written in.
  String get startersTitle =>
      pick(en: 'Not sure where to start?', hinglish: 'Kahan se shuru karein?');

  /// A tap puts one in the message box; it is never sent by itself.
  List<String> get starters => [
    pick(
      en: 'What made you swipe right on me?',
      hinglish: 'Mujhe right swipe kyun kiya, sach batao?',
    ),
    pick(
      en: 'Long drive or slow dance?',
      hinglish: 'Long drive ya slow dance?',
    ),
    pick(
      en: 'What does your perfect date night look like?',
      hinglish: 'Tumhari perfect date night kaisi hogi?',
    ),
    pick(
      en: 'What are you looking for: a spark, or forever?',
      hinglish: 'Kya chahiye: ek spark, ya hamesha wala pyaar?',
    ),
  ];

  String get send => pick(en: 'Send', hinglish: 'Bhejo');

  String get messageHint => pick(en: 'Message', hinglish: 'Message likho');
}
