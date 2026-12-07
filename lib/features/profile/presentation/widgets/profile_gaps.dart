import 'package:rasa/core/l10n/strings/profile_strings.dart';

import '../../domain/entities/my_profile.dart';

/// What a missing-profile key (`MyProfile.missing`) is called on screen.
String profileGapLabel(ProfileStrings words, String key) => switch (key) {
  'basics' => words.gapBasics,
  'photo' => words.gapPhoto,
  'bio' => words.gapBio,
  'vibes' => words.gapVibes(MyProfile.minInterests),
  _ => key,
};
