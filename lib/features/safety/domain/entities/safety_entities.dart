import 'package:equatable/equatable.dart';

/// Someone an SOS goes to. [phone] is E.164 digits without '+'.
class TrustedContact extends Equatable {
  const TrustedContact({required this.name, required this.phone});
  final String name;
  final String phone;

  /// "+91 98765 43210" for Indian numbers, "+" and the digits otherwise.
  String get display {
    if (phone.length == 12 && phone.startsWith('91')) {
      return '+91 ${phone.substring(2, 7)} ${phone.substring(7)}';
    }
    return '+$phone';
  }

  @override
  List<Object?> get props => [name, phone];
}

/// A number the SOS sheet always offers.
class Helpline extends Equatable {
  const Helpline({required this.label, required this.number});
  final String label;
  final String number;
  @override
  List<Object?> get props => [label, number];
}

/// India's emergency numbers. Shown even when the app is offline.
const kDefaultHelplines = <Helpline>[
  Helpline(label: 'Police / ambulance', number: '112'),
  Helpline(label: 'Women helpline', number: '181'),
  Helpline(label: 'Cyber fraud', number: '1930'),
  Helpline(label: 'Tele-MANAS (mental health, 24×7)', number: '14416'),
];

/// Where the phone is right now, for the SOS message.
class SosLocation extends Equatable {
  const SosLocation({required this.lat, required this.lng});
  final double lat;
  final double lng;

  String get mapUrl =>
      'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';

  @override
  List<Object?> get props => [lat, lng];
}

/// What the server sends back for an SOS: who to text and which numbers to show.
class SosReceipt extends Equatable {
  const SosReceipt({
    required this.id,
    this.contacts = const [],
    this.helplines = kDefaultHelplines,
  });
  final String id;
  final List<TrustedContact> contacts;
  final List<Helpline> helplines;
  @override
  List<Object?> get props => [id, contacts, helplines];
}

/// Someone I blocked.
class BlockedUser extends Equatable {
  const BlockedUser({
    required this.userId,
    required this.name,
    this.photo = '',
    this.blockedAt,
  });
  final String userId;
  final String name;
  final String photo;
  final DateTime? blockedAt;
  @override
  List<Object?> get props => [userId, name, photo, blockedAt];
}

/// Why someone is being reported. [apiValue] is what the server stores.
enum ReportReason {
  harassment('harassment', 'Harassment or threats'),
  scam('scam', 'Asking for money, UPI or "investments"'),
  fakeProfile('fake_profile', 'Fake profile or catfish'),
  solicitation('solicitation', 'Sexual messages or requests'),
  paidCompanionship('paid_companionship', 'Selling company / "rent a date"'),
  nudity('nudity', 'Nude or sexual photos'),
  underage('underage', 'Looks under 18'),
  other('other', 'Something else');

  const ReportReason(this.apiValue, this.label);
  final String apiValue;
  final String label;
}

/// Where a report was raised from, so head office opens the right thing.
enum ReportContext {
  profile('profile'),
  chat('chat'),
  nearby('nearby'),
  event('event'),
  spa('spa'),
  stay('stay');

  const ReportContext(this.apiValue);
  final String apiValue;
}

/// One privacy switch. [apiField] is the profile field the server stores.
enum PrivacySwitch {
  hidePhotosUntilMatch('hidePhotosUntilMatch'),
  incognito('incognito'),
  firstMoveOnly('firstMoveOnly'),
  verifiedOnly('verifiedOnly');

  const PrivacySwitch(this.apiField);
  final String apiField;
}

/// Who can see me and how — every switch is free.
class PrivacySettings extends Equatable {
  const PrivacySettings({
    this.hasProfile = true,
    this.hidePhotosUntilMatch = false,
    this.incognito = false,
    this.firstMoveOnly = false,
    this.verifiedOnly = false,
    this.hiddenContacts = 0,
  });

  /// Dating switches only apply once a dating profile exists.
  final bool hasProfile;
  final bool hidePhotosUntilMatch;
  final bool incognito;
  final bool firstMoveOnly;
  final bool verifiedOnly;

  /// How many of my contacts' numbers I'm hidden from.
  final int hiddenContacts;

  bool valueOf(PrivacySwitch which) => switch (which) {
    PrivacySwitch.hidePhotosUntilMatch => hidePhotosUntilMatch,
    PrivacySwitch.incognito => incognito,
    PrivacySwitch.firstMoveOnly => firstMoveOnly,
    PrivacySwitch.verifiedOnly => verifiedOnly,
  };

  PrivacySettings withSwitch(PrivacySwitch which, {required bool on}) =>
      switch (which) {
        PrivacySwitch.hidePhotosUntilMatch => copyWith(
          hidePhotosUntilMatch: on,
        ),
        PrivacySwitch.incognito => copyWith(incognito: on),
        PrivacySwitch.firstMoveOnly => copyWith(firstMoveOnly: on),
        PrivacySwitch.verifiedOnly => copyWith(verifiedOnly: on),
      };

  PrivacySettings copyWith({
    bool? hidePhotosUntilMatch,
    bool? incognito,
    bool? firstMoveOnly,
    bool? verifiedOnly,
    int? hiddenContacts,
  }) => PrivacySettings(
    hasProfile: hasProfile,
    hidePhotosUntilMatch: hidePhotosUntilMatch ?? this.hidePhotosUntilMatch,
    incognito: incognito ?? this.incognito,
    firstMoveOnly: firstMoveOnly ?? this.firstMoveOnly,
    verifiedOnly: verifiedOnly ?? this.verifiedOnly,
    hiddenContacts: hiddenContacts ?? this.hiddenContacts,
  );

  @override
  List<Object?> get props => [
    hasProfile,
    hidePhotosUntilMatch,
    incognito,
    firstMoveOnly,
    verifiedOnly,
    hiddenContacts,
  ];
}
