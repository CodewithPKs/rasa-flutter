import 'package:equatable/equatable.dart';

class PromptAnswer extends Equatable {
  const PromptAnswer({required this.question, required this.answer});
  final String question;
  final String answer;
  @override
  List<Object?> get props => [question, answer];
}

/// The signed-in user's own dating profile (what the builder edits).
///
/// Completeness mirrors the server: name + birthday + gender + ≥1 photo +
/// a bio + ≥3 interests. Only complete profiles can use Discover.
class MyProfile extends Equatable {
  const MyProfile({
    this.name = '',
    this.dob,
    this.gender,
    this.showMe = const [],
    this.bio = '',
    this.job = '',
    this.photos = const [],
    this.prompts = const [],
    this.interests = const [],
    this.isDiscoverable = false,
  });

  static const int minInterests = 3;
  static const int maxPhotos = 6;
  static const int maxInterests = 10;
  static const int maxPrompts = 3;

  final String name;
  final DateTime? dob;
  final String? gender; // male | female | non_binary | other
  final List<String> showMe;
  final String bio;
  final String job;
  final List<String> photos; // public URLs (R2)
  final List<PromptAnswer> prompts;
  final List<String> interests;
  final bool isDiscoverable;

  int? get age {
    final d = dob;
    if (d == null) return null;
    final now = DateTime.now();
    var a = now.year - d.year;
    if (now.month < d.month || (now.month == d.month && now.day < d.day)) a--;
    return a;
  }

  bool get hasBasics =>
      name.trim().isNotEmpty &&
      dob != null &&
      gender != null &&
      (age ?? 0) >= 18;
  bool get hasPhoto => photos.isNotEmpty;
  bool get hasBio => bio.trim().isNotEmpty;
  bool get hasInterests => interests.length >= minInterests;
  bool get hasPrompts => prompts.any((p) => p.answer.trim().isNotEmpty);

  /// What Discover needs.
  bool get isComplete => hasBasics && hasPhoto && hasBio && hasInterests;

  /// 5 parts × 20%. Prompts are the bonus that takes you to 100%.
  int get completion =>
      [
        hasBasics,
        hasPhoto,
        hasBio,
        hasInterests,
        hasPrompts,
      ].where((x) => x).length *
      20;

  /// What's still missing for Discover, as keys the UI turns into text:
  /// `basics`, `photo`, `bio`, `vibes`.
  List<String> get missing => [
    if (!hasBasics) 'basics',
    if (!hasPhoto) 'photo',
    if (!hasBio) 'bio',
    if (!hasInterests) 'vibes',
  ];

  MyProfile copyWith({
    String? name,
    DateTime? Function()? dob,
    String? Function()? gender,
    List<String>? showMe,
    String? bio,
    String? job,
    List<String>? photos,
    List<PromptAnswer>? prompts,
    List<String>? interests,
    bool? isDiscoverable,
  }) {
    return MyProfile(
      name: name ?? this.name,
      dob: dob != null ? dob() : this.dob,
      gender: gender != null ? gender() : this.gender,
      showMe: showMe ?? this.showMe,
      bio: bio ?? this.bio,
      job: job ?? this.job,
      photos: photos ?? this.photos,
      prompts: prompts ?? this.prompts,
      interests: interests ?? this.interests,
      isDiscoverable: isDiscoverable ?? this.isDiscoverable,
    );
  }

  @override
  List<Object?> get props => [
    name,
    dob,
    gender,
    showMe,
    bio,
    job,
    photos,
    prompts,
    interests,
    isDiscoverable,
  ];
}
