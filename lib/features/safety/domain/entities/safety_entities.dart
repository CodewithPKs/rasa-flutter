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
