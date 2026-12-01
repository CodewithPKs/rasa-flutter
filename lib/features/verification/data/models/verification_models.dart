import '../../domain/entities/verification_entities.dart';

Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};

class VerificationModel {
  const VerificationModel({
    required this.selfieStatus,
    this.selfieReason = '',
    required this.idStatus,
    this.idReason = '',
    this.idDocType = '',
  });
  final String selfieStatus;
  final String selfieReason;
  final String idStatus;
  final String idReason;
  final String idDocType;

  factory VerificationModel.fromJson(Map<String, dynamic> json) {
    final selfie = _m(json['selfie']);
    final id = _m(json['id']);
    return VerificationModel(
      selfieStatus: (selfie['status'] ?? 'unverified').toString(),
      selfieReason: (selfie['reason'] ?? '').toString(),
      idStatus: (id['status'] ?? 'unverified').toString(),
      idReason: (id['reason'] ?? '').toString(),
      idDocType: (id['docType'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'selfie': {'status': selfieStatus, 'reason': selfieReason},
    'id': {'status': idStatus, 'reason': idReason, 'docType': idDocType},
  };

  factory VerificationModel.fromEntity(Verification e) => VerificationModel(
    selfieStatus: e.selfie.status.apiValue,
    selfieReason: e.selfie.reason,
    idStatus: e.id.status.apiValue,
    idReason: e.id.reason,
    idDocType: e.idDocType,
  );

  Verification toEntity() => Verification(
    selfie: VerificationItem(
      status: VerifyStatus.parse(selfieStatus),
      reason: selfieReason,
    ),
    id: VerificationItem(
      status: VerifyStatus.parse(idStatus),
      reason: idReason,
    ),
    idDocType: idDocType,
  );
}

class SelfieChallengeModel {
  const SelfieChallengeModel({
    required this.id,
    required this.code,
    required this.label,
  });
  final String id;
  final String code;
  final String label;

  factory SelfieChallengeModel.fromJson(Map<String, dynamic> json) {
    final g = _m(json['gesture']);
    return SelfieChallengeModel(
      id: (json['challengeId'] ?? '').toString(),
      code: (g['code'] ?? '').toString(),
      label: (g['label'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'challengeId': id,
    'gesture': {'code': code, 'label': label},
  };

  factory SelfieChallengeModel.fromEntity(SelfieChallenge e) =>
      SelfieChallengeModel(id: e.id, code: e.code, label: e.label);

  SelfieChallenge toEntity() =>
      SelfieChallenge(id: id, code: code, label: label);
}
