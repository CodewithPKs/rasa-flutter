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

/// The pose to copy in the selfie — a fresh one each time.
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

/// IDs head office accepts. Aadhaar only as the masked copy.
enum IdDocType {
  drivingLicence('driving_licence', 'Driving licence'),
  voterId('voter_id', 'Voter ID'),
  passport('passport', 'Passport'),
  pan('pan', 'PAN card'),
  aadhaarMasked(
    'aadhaar_masked',
    'Masked Aadhaar (only last 4 digits showing)',
  );

  const IdDocType(this.apiValue, this.label);
  final String apiValue;
  final String label;
}
