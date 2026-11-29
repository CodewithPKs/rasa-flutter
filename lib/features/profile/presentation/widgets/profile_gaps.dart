/// What a missing-profile key (`MyProfile.missing`) is called on screen.
String profileGapLabel(String key) => switch (key) {
  'basics' => '👤 Naam, birthday, gender',
  'photo' => '📸 Kam se kam 1 pic',
  'bio' => '✍️ Chhota sa bio',
  'vibes' => '✨ 3 vibes',
  _ => key,
};
