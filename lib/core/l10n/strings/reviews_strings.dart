import '../localized_strings.dart';

/// Words on the reviews screens, in English and Hinglish.
class ReviewsStrings extends LocalizedStrings {
  const ReviewsStrings(super.language);

  // Reading reviews

  String get title => pick(en: 'Reviews', hinglish: 'Reviews');

  String get loadFailed =>
      pick(en: 'Couldn’t load reviews', hinglish: 'Reviews load nahi ho paaye');

  String get noneYet =>
      pick(en: 'No reviews yet.', hinglish: 'Abhi tak koi review nahi.');

  /// A spa with no reviews, on its detail page.
  String get noneYetSpa => pick(
    en:
        'No reviews yet. Only people who booked here on Relaxxify can review — so '
        'every review is a real visit.',
    hinglish:
        'Abhi tak koi review nahi. Sirf wahi log review kar sakte hain jinhone '
        'yahan Relaxxify se booking ki — matlab har review ek asli visit hai.',
  );

  /// A home with no reviews, on its detail page.
  String get noneYetStay => pick(
    en: 'No reviews yet. Only guests who stayed here through Relaxxify can review.',
    hinglish:
        'Abhi tak koi review nahi. Sirf wahi guests review kar sakte hain '
        'jinhone Relaxxify se yahan stay kiya.',
  );

  String get showMore => pick(en: 'Show more', hinglish: 'Aur dikhao');

  String seeAll(int count) => pick(
    en: 'See all $count reviews',
    hinglish: 'Saare $count reviews dekho',
  );

  String reviewCount(int count) => pick(
    en: '$count review${count == 1 ? '' : 's'}',
    hinglish: '$count review${count == 1 ? '' : 's'}',
  );

  /// Over the spa's public answer to a review.
  String get replyFromSpa =>
      pick(en: 'Reply from the spa', hinglish: 'Spa ka jawab');

  /// A reviewer whose name the server didn't send.
  String get unnamedAuthor =>
      pick(en: 'Relaxxify user', hinglish: 'Relaxxify user');

  /// What a screen reader says for a row of stars showing [value].
  String ratingOutOfFive(double value) => pick(
    en: '${value.toStringAsFixed(1)} out of 5 stars',
    hinglish: '5 mein se ${value.toStringAsFixed(1)} star',
  );

  /// The words for a review tag [slug] (what the server stores); the slug
  /// itself when the app doesn't know it.
  String tag(String slug) => switch (slug) {
    'clean' => pick(en: 'Clean', hinglish: 'Saaf-suthra'),
    'skilled' => pick(en: 'Skilled therapist', hinglish: 'Expert therapist'),
    'on_time' => pick(en: 'On time', hinglish: 'Time pe'),
    'relaxing' => pick(en: 'Relaxing', hinglish: 'Relaxing'),
    'value' => pick(en: 'Value for money', hinglish: 'Paisa vasool'),
    'friendly' => pick(en: 'Friendly staff', hinglish: 'Friendly staff'),
    'as_described' => pick(
      en: 'As described',
      hinglish: 'Jaisa bataya, waisa hi',
    ),
    'great_host' => pick(en: 'Great host', hinglish: 'Mast host'),
    'safe_area' => pick(en: 'Safe area', hinglish: 'Safe area'),
    'quiet' => pick(en: 'Quiet', hinglish: 'Shaant'),
    'respectful' => pick(en: 'Respectful', hinglish: 'Respectful'),
    'tidy' => pick(en: 'Left it tidy', hinglish: 'Jagah saaf chhodi'),
    'followed_rules' => pick(
      en: 'Followed house rules',
      hinglish: 'House rules follow kiye',
    ),
    'communicative' => pick(
      en: 'Good communication',
      hinglish: 'Achhi baat-cheet',
    ),
    _ => slug,
  };

  // Writing a review

  /// What a star count means, shown under the stars while picking.
  String starMeaning(int rating) => switch (rating) {
    1 => pick(en: 'Bad', hinglish: 'Bekaar'),
    2 => pick(en: 'Not great', hinglish: 'Kuch khaas nahi'),
    3 => pick(en: 'Okay', hinglish: 'Theek-thaak'),
    4 => pick(en: 'Good', hinglish: 'Achha tha'),
    5 => pick(en: 'Loved it', hinglish: 'Ekdum mast'),
    _ => pick(en: 'Tap a star', hinglish: 'Star pe tap karo'),
  };

  String get commentLabel =>
      pick(en: 'A few words (optional)', hinglish: 'Do-chaar shabd (optional)');

  String get commentHintSpa => pick(
    en: 'How was the therapist, the room, the vibe?',
    hinglish: 'Therapist, room, vibe — sab kaisa tha?',
  );

  String get commentHintStay => pick(
    en: 'How was the place and the host?',
    hinglish: 'Jagah aur host kaise the?',
  );

  String get commentHintGuest => pick(
    en: 'How were they as guests?',
    hinglish: 'Guests ke roop mein wo kaise the?',
  );

  String get commentRules => pick(
    en: 'Keep it about the visit — no phone numbers or links.',
    hinglish: 'Sirf visit ki baat karo — phone number ya link nahi.',
  );

  /// Stay reviews stay hidden until both sides have written one.
  String get doubleBlindNote => pick(
    en:
        'Your review stays hidden until the other side reviews too, or 14 days '
        'pass — so nobody writes back in reply.',
    hinglish:
        'Tumhara review tab tak chhupa rahega jab tak doosri side bhi review na '
        'kar de, ya 14 din na ho jaayein — taaki koi badle mein review na '
        'likhe.',
  );

  String get send => pick(en: 'Send review', hinglish: 'Review bhejo');
}
