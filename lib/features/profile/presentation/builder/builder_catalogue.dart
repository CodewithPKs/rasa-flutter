/// Interests ("vibes") — stored as plain labels so they match across users;
/// the emoji is only for display.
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

/// Conversation starters (Gen-Z Hinglish). Picking one + answering it is the
/// bonus 20% that takes a profile to 100%.
const kPrompts = <String>[
  'Mera perfect Sunday…',
  'Green flag jo mujhe pasand hai…',
  'Sabse bada red flag…',
  'Mujhe impress karna hai to…',
  'Two truths and a lie…',
  'Is city mein meri fav jagah…',
  'Main us type ka insaan hoon jo…',
];

const kGenders = <String, String>{
  'female': 'Woman',
  'male': 'Man',
  'non_binary': 'Non-binary',
};

/// "Show me" choices → the genders they map to.
const kShowMe = <String, List<String>>{
  'Women': ['female'],
  'Men': ['male'],
  'Everyone': ['female', 'male', 'non_binary'],
};
