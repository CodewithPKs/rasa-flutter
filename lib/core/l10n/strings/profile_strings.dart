import '../localized_strings.dart';

/// Words on the profile builder and the Profile tab, in English and Hinglish.
/// Prompts and genders are saved on the server by their own fixed value; only
/// the words shown for them change with the language.
class ProfileStrings extends LocalizedStrings {
  const ProfileStrings(super.language);

  // ---------------------------------------------------------------- shared

  String get yourProfile => pick(en: 'Your profile', hinglish: 'Tera profile');

  String percentDone(int percent) =>
      pick(en: '$percent% done', hinglish: '$percent% done');

  /// What a profile still needs before Discover opens.
  String get gapBasics =>
      pick(en: 'Name, birthday, gender', hinglish: 'Naam, birthday, gender');

  String get gapPhoto =>
      pick(en: 'At least 1 pic', hinglish: 'Kam se kam 1 pic');

  String get gapBio => pick(en: 'A short bio', hinglish: 'Chhota sa bio');

  String gapVibes(int min) => pick(en: '$min vibes', hinglish: '$min vibes');

  // ---------------------------------------------------------------- Profile tab

  String get phoneVerified =>
      pick(en: 'Phone verified', hinglish: 'Phone verified hai');

  String get plusTitle =>
      pick(en: 'Get Plus, just\u00A0₹49', hinglish: 'Plus le, sirf ₹49');

  String get plusSubtitle => pick(
    en: 'Unlimited likes + 10% off spas',
    // "See who likes you" is free for everyone, so Plus only promises its
    // real perks here.
    hinglish: 'Unlimited likes + spas pe 10% off',
  );

  // The groups of rows.
  String get groupBookings => pick(en: 'Bookings', hinglish: 'Bookings');
  String get groupHosting => pick(en: 'Hosting', hinglish: 'Hosting');
  String get groupSafety =>
      pick(en: 'Privacy and safety', hinglish: 'Privacy aur safety');
  String get groupSettings => pick(en: 'Settings', hinglish: 'Settings');

  /// What a screen reader says for the portrait.
  String get portraitLabel =>
      pick(en: 'Your photo. Edit profile.', hinglish: 'Teri photo. Edit karo.');

  String get editProfile =>
      pick(en: 'Edit profile', hinglish: 'Profile edit karo');

  String get editProfileHint => pick(
    en: 'Pics, bio, vibes, prompts',
    hinglish: 'Pics, bio, vibes, prompts',
  );

  String get location => pick(en: 'Location', hinglish: 'Location');

  String get hostEvent =>
      pick(en: 'Host an event', hinglish: 'Event host karo');

  String get hostEventHint => pick(
    en: '₹9 organiser pass, open to all',
    hinglish: '₹9 organiser pass, sabke liye',
  );

  String get myTrips => pick(en: 'My trips', hinglish: 'Mere trips');

  String get myTripsHint =>
      pick(en: 'Homes you’ve booked', hinglish: 'Jo homes tumne book kiye');

  String get hostHome =>
      pick(en: 'Host your home', hinglish: 'Apna ghar host karo');

  String get hostHomeHint => pick(
    en: 'Earn from verified guests',
    hinglish: 'Verified guests se kamao',
  );

  String get myBookings => pick(en: 'My bookings', hinglish: 'Meri bookings');

  String get myBookingsHint =>
      pick(en: 'Spa and event tickets', hinglish: 'Spa aur event tickets');

  String get getVerified => pick(en: 'Get verified', hinglish: 'Verified bano');

  String get getVerifiedHint =>
      pick(en: 'A free selfie check', hinglish: 'Selfie check, bilkul free');

  String get privacy =>
      pick(en: 'Privacy & visibility', hinglish: 'Privacy aur visibility');

  String get privacyHint => pick(
    en: 'Choose who can see you',
    hinglish: 'Tumhe kaun dekhe, tum decide karo',
  );

  String get safetyCenter =>
      pick(en: 'Safety center', hinglish: 'Safety center');

  String get safetyCenterHint => pick(
    en: 'SOS and trusted contacts',
    hinglish: 'SOS aur trusted contacts',
  );

  String get logOut => pick(en: 'Log out', hinglish: 'Log out karo');

  // ------------------------------------------------------ completion card

  String get profileLive =>
      pick(en: 'Your profile is live', hinglish: 'Profile live hai');

  String profilePercentDone(int percent) =>
      pick(en: 'Profile $percent% done', hinglish: 'Profile $percent% done');

  String get liveAddPrompt => pick(
    en: 'People can see you on Discover. Add a prompt to hit 100%.',
    hinglish:
        'Log tujhe Discover pe dekh rahe hain. Ek prompt daal aur 100% kar.',
  );

  /// [gaps] is the list of what's missing, already joined.
  String toUnlockDiscover(String gaps) => pick(
    en: 'To unlock Discover: $gaps',
    hinglish: 'Discover unlock karne ke liye: $gaps',
  );

  String get polishProfile =>
      pick(en: 'Polish your profile', hinglish: 'Profile polish kar');

  String get completeIt => pick(en: 'Complete it', hinglish: 'Complete kar');

  // ---------------------------------------------------------------- builder

  String get builderTitle =>
      pick(en: 'Set your vibe', hinglish: 'Apna vibe set kar');

  String get savedLive => pick(
    en: 'Your profile is live! 🎉 Go check out Discover',
    hinglish: 'Profile live hai! 🎉 Ab Discover pe ja',
  );

  String get savedNeedsMore => pick(
    en: 'Saved! Fill in a bit more to unlock Discover 🔓',
    hinglish: 'Saved! Thoda aur bhar de to Discover unlock ho jayega 🔓',
  );

  /// Saving was stopped: the basics (with the 18+ birthday) are missing.
  String get basicsFirst => pick(
    en: 'Fill in the basics first — name, birthday (18+) and gender 🙏',
    hinglish: 'Basics pehle bhar do — naam, birthday (18+) aur gender 🙏',
  );

  String get photoUploadFailed => pick(
    en: "Couldn't upload that pic. Please try again.",
    hinglish: 'Pic upload nahi hui. Dobara try karo.',
  );

  /// [step] counts from 1.
  String stepOf(int step, int total) =>
      pick(en: 'Step $step of $total', hinglish: 'Step $step / $total');

  /// The five steps, in order.
  List<String> get steps => [
    pick(en: 'Basics', hinglish: 'Basics'),
    pick(en: 'Pics', hinglish: 'Pics'),
    pick(en: 'About', hinglish: 'Apne baare mein'),
    pick(en: 'Vibes', hinglish: 'Vibes'),
    pick(en: 'Prompts', hinglish: 'Prompts'),
  ];

  String get goLive => pick(en: 'Done — go live', hinglish: 'Live karo');

  String get next => pick(en: 'Next', hinglish: 'Aage chal');

  // Step 1: basics

  String get birthdayPickerTitle =>
      pick(en: 'Your birthday', hinglish: 'Tera birthday');

  String get basicsTitle => pick(en: 'Basics first', hinglish: 'Pehle basics');

  String get basicsHint => pick(
    en:
        'All of this shows on your card. Keep it real — faking it gets you '
        'nowhere.',
    hinglish:
        'Ye sab tera card pe dikhega. Real rakh, fake se kuch nahi milta.',
  );

  String get nameLabel => pick(en: 'Name', hinglish: 'Naam');

  String get nameHint =>
      pick(en: 'Your first name', hinglish: 'Tera first name');

  String get birthdayLabel => pick(en: 'Birthday', hinglish: 'Birthday');

  String get pickBirthday =>
      pick(en: 'Pick your birthday', hinglish: 'Birthday select kar');

  /// [date] comes formatted, e.g. `5/10/2001`.
  String birthdayWithAge(String date, int age) =>
      pick(en: '$date · $age yrs', hinglish: '$date · $age saal');

  String get iAm => pick(en: 'I am', hinglish: 'Main hoon');

  String get genderWoman => pick(en: 'Woman', hinglish: 'Ladki');
  String get genderMan => pick(en: 'Man', hinglish: 'Ladka');
  String get genderNonBinary => pick(en: 'Non-binary', hinglish: 'Non-binary');

  String get showMe => pick(en: 'Show me', hinglish: 'Mujhe dikhao');

  String get showWomen => pick(en: 'Women', hinglish: 'Ladkiyan');
  String get showMen => pick(en: 'Men', hinglish: 'Ladke');
  String get showEveryone => pick(en: 'Everyone', hinglish: 'Sab');

  // Step 2: pics

  String get photosTitle =>
      pick(en: 'Drop your best pics', hinglish: 'Apni best pics daal');

  String get photosHint => pick(
    en:
        'You need at least 1. 3+ pics = 2x more matches. Your first pic '
        'is your main card.',
    hinglish:
        'Kam se kam 1 chahiye. 3+ pics = 2x zyada matches. Pehli pic tera '
        'main card banegi.',
  );

  String get addPhoto => pick(en: 'Add a photo', hinglish: 'Photo daal');

  /// The badge on the first photo.
  String get mainPhoto => pick(en: 'Main', hinglish: 'Main');

  // Step 3: about

  String get aboutTitle =>
      pick(en: 'A little about you', hinglish: 'Thoda apne baare mein');

  String get aboutHint => pick(
    en: '2–3 lines is plenty. Write what makes you, you.',
    hinglish: '2-3 lines kaafi hain. Jo tujhe tu banata hai wahi likh.',
  );

  String get bioLabel => pick(en: 'Bio', hinglish: 'Bio');

  String get bioHint => pick(
    en: 'Chai > coffee, long drives on weekends, and a soft spot for dogs 🐶',
    hinglish: 'Chai > coffee, weekend pe long drives, aur dogs se pyaar 🐶',
  );

  String get jobLabel => pick(
    en: 'What do you do? (optional)',
    hinglish: 'Kya kaam karte ho? (optional)',
  );

  String get jobHint => pick(
    en: 'Product designer, MBA student, founder…',
    hinglish: 'Product designer, MBA student, founder…',
  );

  // Step 4: vibes

  String get vibesTitle =>
      pick(en: "What's your vibe?", hinglish: 'Tere vibes kya hain?');

  String vibesHint(int min) => pick(
    en: 'Pick at least $min — people with the same vibes show up first.',
    hinglish:
        'Kam se kam $min chun — same vibes wale log tujhe pehle dikhenge.',
  );

  String vibesPicked(int picked, int max) =>
      pick(en: '$picked/$max selected', hinglish: '$picked/$max chune');

  // Step 5: prompts

  String get promptsTitle =>
      pick(en: 'Conversation starters', hinglish: 'Baat shuru karne ke liye');

  String promptsHint(int max) => pick(
    en:
        'Optional, but profiles with prompts get 3x more first messages. '
        'Max $max.',
    hinglish:
        'Optional, but prompts wale profiles pe 3x zyada pehle messages aate '
        'hain. Max $max.',
  );

  String get pickPrompt => pick(en: 'Pick a prompt', hinglish: 'Prompt chun');

  String get removePrompt => pick(en: 'Remove', hinglish: 'Hatao');

  String get answerHint =>
      pick(en: 'Write your answer…', hinglish: 'Apna jawab likh…');

  // The prompts themselves. The server keeps the Hinglish wording as the
  // saved value (`kPrompts`); these are only what the screen shows.

  String get promptPerfectSunday =>
      pick(en: 'My perfect Sunday…', hinglish: 'Mera perfect Sunday…');

  String get promptGreenFlag => pick(
    en: 'A green flag I love…',
    hinglish: 'Green flag jo mujhe pasand hai…',
  );

  String get promptRedFlag =>
      pick(en: 'The biggest red flag…', hinglish: 'Sabse bada red flag…');

  String get promptImpressMe =>
      pick(en: 'To impress me…', hinglish: 'Mujhe impress karna hai to…');

  String get promptTwoTruths =>
      pick(en: 'Two truths and a lie…', hinglish: 'Two truths and a lie…');

  String get promptFavSpot => pick(
    en: 'My fave spot in this city…',
    hinglish: 'Is city mein meri fav jagah…',
  );

  String get promptKindOfPerson => pick(
    en: "I'm the kind of person who…",
    hinglish: 'Main us type ka insaan hoon jo…',
  );
}
