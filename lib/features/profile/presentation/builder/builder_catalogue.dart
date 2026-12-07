import 'package:rasa/core/l10n/strings/profile_strings.dart';

/// Interests ("vibes") — stored as plain labels so they match across users;
/// the emoji is only for display. Like city names, the saved word is also the
/// word on screen: it reads the same in English and Hinglish, and other
/// people's cards show it exactly as saved.
const kVibes = <String, String>{
  'Cafés': '☕',
  'Chai': '🫖',
  'Street food': '🌮',
  'Foodie': '🍕',
  'Gym': '💪',
  'Trekking': '🏔️',
  'Long drives': '🚗',
  'Biking': '🏍️',
  'Travel': '✈️',
  'Music': '🎧',
  'Dance': '💃',
  'Movies': '🍿',
  'Anime': '🍥',
  'Gaming': '🎮',
  'Board games': '🎲',
  'Cricket': '🏏',
  'Books': '📚',
  'Yoga': '🧘',
  'Photography': '📸',
  'Art': '🎨',
  'Stand-up': '🎤',
  'Fashion': '👟',
  'Coding': '💻',
  'Pets': '🐶',
};

String vibeLabel(String v) => kVibes[v] == null ? v : '${kVibes[v]} $v';

/// Conversation starters. Picking one + answering it is the bonus 20% that
/// takes a profile to 100%. The server saves the question as written here
/// (the Hinglish wording), whatever the app language; [promptLabel] gives the
/// words shown for it.
const kPrompts = <String>[
  'Mera perfect Sunday…',
  'Green flag jo mujhe pasand hai…',
  'Sabse bada red flag…',
  'Mujhe impress karna hai to…',
  'Two truths and a lie…',
  'Is city mein meri fav jagah…',
  'Main us type ka insaan hoon jo…',
];

/// A saved prompt question in the app language. A question that isn't in
/// [kPrompts] (an older or unknown one) shows as it was saved.
String promptLabel(ProfileStrings words, String question) => switch (question) {
  'Mera perfect Sunday…' => words.promptPerfectSunday,
  'Green flag jo mujhe pasand hai…' => words.promptGreenFlag,
  'Sabse bada red flag…' => words.promptRedFlag,
  'Mujhe impress karna hai to…' => words.promptImpressMe,
  'Two truths and a lie…' => words.promptTwoTruths,
  'Is city mein meri fav jagah…' => words.promptFavSpot,
  'Main us type ka insaan hoon jo…' => words.promptKindOfPerson,
  _ => question,
};

/// The genders the server knows, in the order the chips show them.
const kGenders = <String>['female', 'male', 'non_binary'];

String genderLabel(ProfileStrings words, String gender) => switch (gender) {
  'female' => words.genderWoman,
  'male' => words.genderMan,
  'non_binary' => words.genderNonBinary,
  _ => gender,
};

/// "Show me" choices → the genders they map to (what the server saves).
const kShowMe = <String, List<String>>{
  'women': ['female'],
  'men': ['male'],
  'everyone': ['female', 'male', 'non_binary'],
};

String showMeLabel(ProfileStrings words, String choice) => switch (choice) {
  'women' => words.showWomen,
  'men' => words.showMen,
  _ => words.showEveryone,
};
