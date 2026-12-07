import 'package:equatable/equatable.dart';

enum VerifyStatus {
  unverified('unverified'),
  pending('pending'),
  verified('verified'),
  rejected('rejected');

  const VerifyStatus(this.apiValue);
  final String apiValue;

  static VerifyStatus parse(Object? v) => VerifyStatus.values.firstWhere(
    (s) => s.apiValue == v,
    orElse: () => VerifyStatus.unverified,
  );
}

/// One check (selfie or ID): where it stands and, if rejected, why.
class VerificationItem extends Equatable {
  const VerificationItem({
    this.status = VerifyStatus.unverified,
    this.reason = '',
  });
  final VerifyStatus status;
  final String reason;

  bool get verified => status == VerifyStatus.verified;
  bool get pending => status == VerifyStatus.pending;

  @override
  List<Object?> get props => [status, reason];
}

/// Both checks for the signed-in person.
class Verification extends Equatable {
  const Verification({
    this.selfie = const VerificationItem(),
    this.id = const VerificationItem(),
    this.idDocType = '',
  });
  final VerificationItem selfie;
  final VerificationItem id;
  final String idDocType;

  @override
  List<Object?> get props => [selfie, id, idDocType];
}

/// The pose to copy in the selfie — a fresh one each time. [label] is the
/// server's words for it, shown as they are.
class SelfieChallenge extends Equatable {
  const SelfieChallenge({
    required this.id,
    required this.code,
    required this.label,
  });
  final String id;
  final String code;
  final String label;
  @override
  List<Object?> get props => [id, code, label];
}

/// IDs head office accepts. Aadhaar only as the masked copy. [apiValue] is
/// what the server stores; the words for each come from
/// `context.l10n.verification`.
enum IdDocType {
  drivingLicence('driving_licence'),
  voterId('voter_id'),
  passport('passport'),
  pan('pan'),
  aadhaarMasked('aadhaar_masked');

  const IdDocType(this.apiValue);
  final String apiValue;
}
