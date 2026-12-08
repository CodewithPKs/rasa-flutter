import '../localized_strings.dart';

/// Words on the safety centre: SOS, trusted contacts, report, block and
/// privacy, in English and Hinglish.
///
/// Plain and clear in both languages, with no slang or jokes: someone may be
/// in danger when they read these.
class SafetyStrings extends LocalizedStrings {
  const SafetyStrings(super.language);

  // Safety centre

  String get centerTitle =>
      pick(en: 'Safety center', hinglish: 'Safety center');

  /// SMS or WhatsApp would not open.
  String get appDidNotOpen => pick(
    en: 'Could not open the app on this phone.',
    hinglish: 'Is phone pe app nahi khul paaya.',
  );

  /// The dialer would not open for [number].
  String dialerDidNotOpen(String number) => pick(
    en: 'Could not open the dialer — dial $number yourself.',
    hinglish: 'Dialer nahi khul paaya — khud $number dial karo.',
  );

  String get trustedContacts =>
      pick(en: 'Trusted contacts', hinglish: 'Trusted contacts');

  /// Under "Trusted contacts" while nobody is added.
  String get trustedContactsHint => pick(
    en: 'Add up to 3 people your SOS goes to',
    hinglish: 'Zyada se zyada 3 log add karo, jinke paas tumhara SOS jaayega',
  );

  String get blockedPeople =>
      pick(en: 'Blocked people', hinglish: 'Block kiye hue log');

  String get blockedPeopleHint => pick(
    en: 'They can’t see you or message you anywhere on Relaxxify',
    hinglish:
        'Ye log Relaxxify pe kahin bhi tumhe dekh ya message nahi kar sakte',
  );

  String get reportSomeone =>
      pick(en: 'Report someone', hinglish: 'Kisi ko report karo');

  String get reportSomeoneHint => pick(
    en: 'A person at Relaxxify reviews every report',
    hinglish: 'Har report Relaxxify ki team ka ek insaan khud dekhta hai',
  );

  String get howToReportTitle =>
      pick(en: 'How to report', hinglish: 'Report kaise karein');

  String get howToReportMessage => pick(
    en:
        'Open their chat or profile and tap ⋮ → Report. Reporting blocks them '
        'too, and they are not told who reported. If you are in danger right '
        'now, call 112.',
    hinglish:
        'Unki chat ya profile kholo aur ⋮ → Report dabao. Report karne se wo '
        'block bhi ho jaate hain, aur unhe nahi bataya jaata ki report kisne '
        'kiya. Agar tum abhi khatre mein ho, to 112 call karo.',
  );

  /// Short safety tips under the SOS button.
  List<String> get tips => [
    pick(
      en: 'Meet in public for the first few dates.',
      hinglish: 'Shuru ki kuch dates mein public jagah pe hi milo.',
    ),
    pick(
      en:
          'Don’t move to WhatsApp or a video call with someone you just met — '
          'that’s how most sextortion starts.',
      hinglish:
          'Jinse abhi mulaqat hui hai, unke saath WhatsApp ya video call pe '
          'mat jao — zyadatar sextortion aise hi shuru hota hai.',
    ),
    pick(
      en: 'Never send money, your UPI PIN or an OTP to someone you met here.',
      hinglish:
          'Yahan mile kisi bhi insaan ko paise, apna UPI PIN ya OTP kabhi mat '
          'bhejo.',
    ),
    pick(
      en: 'Home visits only with therapists shown in the app.',
      hinglish: 'Home visit sirf app mein dikhne waale therapists ke saath.',
    ),
  ];

  // SOS

  /// The big red button's word, the same in both languages.
  String get sos => 'SOS';

  /// What a screen reader says for the SOS button.
  String get sosButtonLabel => pick(
    en: 'SOS. Hold for 2 seconds.',
    hinglish: 'SOS. 2 second tak dabaye rakho.',
  );

  String get gettingLocation => pick(
    en: 'Getting your location…',
    hinglish: 'Tumhari location le rahe hain…',
  );

  String get sosHowItWorks => pick(
    en:
        'Hold for 2 seconds. You get one-tap buttons to call 112 and to text '
        'your location to your trusted contacts.',
    hinglish:
        '2 second tak dabaye rakho. Phir 112 call karne aur trusted contacts '
        'ko apni location SMS karne ke ek-tap buttons milenge.',
  );

  String get call112Now =>
      pick(en: 'Call 112 now', hinglish: 'Abhi 112 call karo');

  String get getHelpNow => pick(en: 'Get help now', hinglish: 'Abhi madad lo');

  String get noLocationNote => pick(
    en:
        'We couldn’t get your location. The message asks your contacts to call '
        'you.',
    hinglish:
        'Tumhari location nahi mil paayi. Message mein contacts se tumhe call '
        'karne ko kaha gaya hai.',
  );

  String get locationInMessageNote => pick(
    en: 'Your location is in the message, as a map link.',
    hinglish: 'Message mein tumhari location ka map link hai.',
  );

  String get call112PoliceAmbulance => pick(
    en: 'Call 112 (police / ambulance)',
    hinglish: '112 call karo (police / ambulance)',
  );

  /// The button that texts the location to every trusted contact at once:
  /// [firstName] when there is one contact, otherwise how many ([count]).
  String textMyLocation(int count, String firstName) => count == 1
      ? pick(
          en: 'Text my location to $firstName',
          hinglish: 'Meri location $firstName ko SMS karo',
        )
      : pick(
          en: 'Text my location to $count contacts',
          hinglish: 'Meri location $count contacts ko SMS karo',
        );

  String get smsWorksOffline => pick(
    en: 'SMS works without internet — just press send.',
    hinglish: 'SMS bina internet ke bhi jaata hai — bas send dabao.',
  );

  String whatsAppContact(String name) =>
      pick(en: 'WhatsApp $name', hinglish: '$name ko WhatsApp karo');

  String get sendMyLocation => pick(
    en: 'Send my location to someone',
    hinglish: 'Meri location kisi ko bhejo',
  );

  /// What a helpline is for, by its [number]; null for a number the app
  /// doesn't know (the server's own label is shown then).
  String? helplineLabel(String number) => switch (number) {
    '112' => pick(en: 'Police / ambulance', hinglish: 'Police / ambulance'),
    '181' => pick(en: 'Women helpline', hinglish: 'Mahila helpline'),
    '1930' => pick(en: 'Cyber fraud', hinglish: 'Cyber fraud'),
    '14416' => pick(
      en: 'Tele-MANAS (mental health, 24×7)',
      hinglish: 'Tele-MANAS (mental health, 24×7)',
    ),
    '1098' => pick(en: 'Childline', hinglish: 'Childline'),
    _ => null,
  };

  String get sosLogged => pick(
    en: 'This SOS is also logged for Relaxxify’s safety team.',
    hinglish: 'Ye SOS Relaxxify ki safety team ke paas bhi record ho gaya hai.',
  );

  String get sosNotLogged => pick(
    en: 'No internet — calls and SMS still work.',
    hinglish: 'Internet nahi hai — call aur SMS phir bhi chalenge.',
  );

  /// The text that goes to trusted contacts — plain and to the point.
  /// [mapUrl] is the phone's location as a map link, null when unknown.
  String sosMessage(String? mapUrl) => mapUrl == null
      ? pick(
          en:
              'SOS from Relaxxify: I need help. I could not share my location — '
              "please call me now. If you can't reach me, call 112.",
          hinglish:
              'Relaxxify se SOS: Mujhe madad chahiye. Meri location share nahi ho '
              'paayi — please mujhe abhi call karo. Agar mujhse baat na ho '
              'paaye, to 112 call karo.',
        )
      : pick(
          en:
              'SOS from Relaxxify: I need help. My location right now: $mapUrl — '
              "please call me. If you can't reach me, call 112.",
          hinglish:
              'Relaxxify se SOS: Mujhe madad chahiye. Meri abhi ki location: '
              '$mapUrl — please mujhe call karo. Agar mujhse baat na ho paaye, '
              'to 112 call karo.',
        );

  // Report and block

  String reportPerson(String name) =>
      pick(en: 'Report $name', hinglish: '$name ko report karo');

  String get reportPersonHint => pick(
    en: 'A person at Relaxxify reviews it. They aren’t told it was you.',
    hinglish:
        'Relaxxify ki team ka ek insaan ise dekhega. Unhe nahi bataya jaayega ki '
        'report tumne kiya.',
  );

  String blockPerson(String name) =>
      pick(en: 'Block $name', hinglish: '$name ko block karo');

  String get blockPersonHint => pick(
    en: 'You won’t see each other anywhere on Relaxxify.',
    hinglish: 'Relaxxify pe kahin bhi ek-doosre ki profile nahi dikhegi.',
  );

  String get reportIntro => pick(
    en: 'What happened? A person at Relaxxify reviews every report.',
    hinglish:
        'Kya hua? Har report Relaxxify ki team ka ek insaan khud dekhta hai.',
  );

  String get reasonHarassment =>
      pick(en: 'Harassment or threats', hinglish: 'Harassment ya dhamki');

  String get reasonScam => pick(
    en: 'Asking for money, UPI or "investments"',
    hinglish: 'Paise, UPI ya "investment" maangna',
  );

  String get reasonFakeProfile =>
      pick(en: 'Fake profile or catfish', hinglish: 'Fake profile ya catfish');

  String get reasonSolicitation => pick(
    en: 'Sexual messages or requests',
    hinglish: 'Sexual messages ya requests',
  );

  String get reasonPaidCompanionship => pick(
    en: 'Selling company / "rent a date"',
    hinglish: 'Paise lekar company dena / "rent a date"',
  );

  String get reasonNudity =>
      pick(en: 'Nude or sexual photos', hinglish: 'Nude ya sexual photos');

  String get reasonUnderage =>
      pick(en: 'Looks under 18', hinglish: '18 saal se kam umar lagti hai');

  String get reasonOther => pick(en: 'Something else', hinglish: 'Kuch aur');

  String get reportDetailsLabel =>
      pick(en: 'Anything else? (optional)', hinglish: 'Aur kuch? (optional)');

  String get reportDetailsHint => pick(
    en: 'What did they say or do?',
    hinglish: 'Unhone kya kaha ya kiya?',
  );

  String alsoBlock(String name) =>
      pick(en: 'Also block $name', hinglish: '$name ko block bhi karo');

  String get dangerCall112 => pick(
    en: 'If anyone is in danger right now, call 112.',
    hinglish: 'Agar koi abhi khatre mein hai, to 112 call karo.',
  );

  String get sendReport => pick(en: 'Send report', hinglish: 'Report bhejo');

  String blockQuestion(String name) =>
      pick(en: 'Block $name?', hinglish: '$name ko block karna hai?');

  String get blockExplainer => pick(
    en:
        'You won’t see each other in Discover, likes, chat or Nearby, and your '
        'match ends. They aren’t told. You can unblock later from the Safety '
        'center.',
    hinglish:
        'Discover, likes, chat ya Nearby mein ek-doosre ki profile nahi '
        'dikhegi, aur match khatam ho jaayega. Unhe bataya nahi jaayega. Baad '
        'mein Safety center se unblock kiya ja sakta hai.',
  );

  String get block => pick(en: 'Block', hinglish: 'Block karo');

  // Blocked people

  String get loadFailed =>
      pick(en: 'Could not load', hinglish: 'Load nahi ho paaya');

  String get unblockFailed =>
      pick(en: 'Could not unblock', hinglish: 'Unblock nahi ho paaya');

  String get noneBlocked => pick(
    en: 'You haven’t blocked anyone.',
    hinglish: 'Tumne abhi tak kisi ko block nahi kiya.',
  );

  /// A blocked person whose name the server didn't send.
  String get unnamedPerson =>
      pick(en: 'Relaxxify user', hinglish: 'Relaxxify user');

  String unblockQuestion(String name) =>
      pick(en: 'Unblock $name?', hinglish: '$name ko unblock karna hai?');

  String get unblockExplainer => pick(
    en:
        'You may see each other in Discover and Nearby again. Your old match '
        'and chat don’t come back.',
    hinglish:
        'Discover aur Nearby mein ek-doosre ki profile phir se dikh sakti hai. '
        'Purana match aur chat wapas nahi aayenge.',
  );

  String get unblock => pick(en: 'Unblock', hinglish: 'Unblock karo');

  // Trusted contacts

  String get contactsSaved => pick(
    en: 'Trusted contacts saved ✅',
    hinglish: 'Trusted contacts save ho gaye ✅',
  );

  String get contactsLoadFailed => pick(
    en: 'Could not load your contacts',
    hinglish: 'Tumhare contacts load nahi ho paaye',
  );

  String get trustedContactsExplainer => pick(
    en:
        'When you hold SOS, the app opens SMS and WhatsApp to these people with '
        'your location filled in. They are not told anything until you press '
        'send.',
    hinglish:
        'SOS hold karne par app in logon ke liye SMS aur WhatsApp kholta hai, '
        'jisme tumhari location pehle se likhi hoti hai. Send dabaane tak unhe '
        'kuch nahi bataya jaata.',
  );

  String get noTrustedContacts => pick(
    en: 'No one added yet. Add a parent, sibling or close friend.',
    hinglish:
        'Abhi tak koi add nahi hua. Mummy-papa, bhai-behen ya kisi close friend '
        'ko add karo.',
  );

  String get addPerson =>
      pick(en: 'Add a person', hinglish: 'Kisi ko add karo');

  String get contactName => pick(en: 'Name', hinglish: 'Naam');

  String get contactNameHint => pick(en: 'e.g. Mummy', hinglish: 'jaise Mummy');

  String get contactPhone => pick(en: 'Phone', hinglish: 'Phone');

  String get removeContact => pick(en: 'Remove', hinglish: 'Hatao');

  // Privacy and visibility

  String get privacyTitle =>
      pick(en: 'Privacy & visibility', hinglish: 'Privacy aur visibility');

  String get privacyLoadFailed => pick(
    en: 'Could not load your privacy settings',
    hinglish: 'Tumhari privacy settings load nahi ho paayi',
  );

  String get saveFailed => pick(
    en: 'Could not save. Try again.',
    hinglish: 'Save nahi ho paaya. Dobara try karo.',
  );

  /// After hiding from the phone's contacts.
  String hiddenFromContacts(int count) => pick(
    en: 'Hidden from $count contact${count == 1 ? '' : 's'} ✅',
    hinglish: 'Tumhe $count contact${count == 1 ? '' : 's'} se hide kar diya ✅',
  );

  String get contactsCanSeeYou => pick(
    en: 'Your contacts can see you again',
    hinglish: 'Tumhare contacts ab tumhe phir se dekh sakte hain',
  );

  String get privacyIntro => pick(
    en: 'You decide who sees you. Every switch here is free.',
    hinglish:
        'Tumhe kaun dekhe, ye tum decide karo. Yahan har switch free hai.',
  );

  String get datingSection => pick(en: 'Dating', hinglish: 'Dating');

  String get noDatingProfile => pick(
    en:
        'These switches work once your dating profile is made. '
        'Profile → Edit profile.',
    hinglish:
        'Ye switches tabhi chalenge jab tumhari dating profile ban jaayegi. '
        'Profile → Profile edit karo.',
  );

  String get hidePhotosTitle => pick(
    en: 'Hide my photos until we match',
    hinglish: 'Match hone tak meri photos chhupao',
  );

  String get hidePhotosDetail => pick(
    en:
        'People see your name, age and vibe. Photos unlock only after you both '
        'like each other.',
    hinglish:
        'Log tumhara naam, umar aur vibe dekhenge. Photos tabhi dikhengi jab '
        'dono ek-doosre ko like karein.',
  );

  String get incognitoTitle => pick(en: 'Incognito', hinglish: 'Incognito');

  String get incognitoDetail => pick(
    en: 'Only people you have liked can see you in Discover.',
    hinglish:
        'Discover mein tumhe sirf wahi log dekh sakte hain jinhe tumne like '
        'kiya hai.',
  );

  String get firstMoveTitle =>
      pick(en: 'I message first', hinglish: 'Pehla message mera');

  String get firstMoveDetail => pick(
    en: 'After a match, the chat opens only when you send the first message.',
    hinglish: 'Match ke baad chat tabhi khulegi jab pehla message tum bhejo.',
  );

  String get verifiedOnlyTitle =>
      pick(en: 'Verified profiles only', hinglish: 'Sirf verified profiles');

  String get verifiedOnlyDetail => pick(
    en: 'Discover shows only people who passed the selfie check ✓.',
    hinglish:
        'Discover mein sirf wahi log dikhenge jinka selfie check pass hua hai ✓.',
  );

  String get hideFromContactsTitle => pick(
    en: 'Hide me from my contacts',
    hinglish: 'Mere contacts se mujhe hide karo',
  );

  String hiddenFromNumbers(int count) => pick(
    en: 'Hidden from $count number${count == 1 ? '' : 's'} in your contacts',
    hinglish:
        'Tumhare contacts ke $count number${count == 1 ? '' : 's'} se hidden ho',
  );

  String get hideFromContactsExplainer => pick(
    en:
        'People saved in your phone — family, relatives, your ex — won’t see '
        'you in Discover or Nearby, and you won’t see them.',
    hinglish:
        'Phone mein saved log — family, rishtedaar, ex — tumhe Discover ya '
        'Nearby mein nahi dekh payenge, aur wo tumhe bhi nahi dikhenge.',
  );

  String get contactsDisclosure => pick(
    en:
        'To do this, Relaxxify reads only the phone numbers in your contacts (never '
        'names or anything else). Our server turns each number into a locked '
        'code and keeps only that code. Turn it off any time and the codes are '
        'deleted.',
    hinglish:
        'Iske liye Relaxxify tumhare contacts se sirf phone numbers padhta hai (naam '
        'ya kuch aur kabhi nahi). Hamara server har number ko ek locked code '
        'mein badal deta hai aur sirf wahi code rakhta hai. Kabhi bhi band '
        'karo, codes delete ho jaayenge.',
  );

  String get updateFromContacts => pick(
    en: 'Update from my contacts',
    hinglish: 'Mere contacts se update karo',
  );

  String get allowContactsAndHide => pick(
    en: 'Allow contacts & hide me',
    hinglish: 'Allow karo aur mujhe hide karo',
  );

  String get stopHiding => pick(
    en: 'Stop hiding from contacts',
    hinglish: 'Contacts se hide karna band karo',
  );

  String get screenshotsBlocked => pick(
    en:
        'Screenshots and screen recording are blocked on Discover, so nobody '
        'can capture your photos there.',
    hinglish:
        'Discover pe screenshot aur screen recording band hai, taaki wahan koi '
        'tumhari photos capture na kar sake.',
  );

  /// The person said no to reading contacts (or turned it off in Settings).
  String get contactsPermissionOff => pick(
    en:
        'Contacts permission is off. Allow it in Settings → Apps → Relaxxify → '
        'Permissions, then try again.',
    hinglish:
        'Contacts ki permission band hai. Settings → Apps → Relaxxify → Permissions '
        'mein allow karo, phir dobara try karo.',
  );

  String get noContactNumbers => pick(
    en: 'No phone numbers found in your contacts.',
    hinglish: 'Tumhare contacts mein koi phone number nahi mila.',
  );
}
