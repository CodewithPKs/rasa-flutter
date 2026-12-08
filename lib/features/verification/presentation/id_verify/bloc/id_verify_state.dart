part of 'id_verify_bloc.dart';

enum IdVerifyStatus { initial, loading, ready, failure }

class IdVerifyState extends Equatable {
  const IdVerifyState({
    this.status = IdVerifyStatus.initial,
    this.verification = const Verification(),
    this.docType,
    this.last4 = '',
    this.photoPath,
    this.busy = false,
    this.failure,
  });

  final IdVerifyStatus status;
  final Verification verification;
  final IdDocType? docType;
  final String last4;
  final String? photoPath;
  final bool busy;
  final Failure? failure;

  static final _last4 = RegExp(r'^[A-Za-z0-9]{4}$');
  static final _digits4 = RegExp(r'^\d{4}$');

  /// An Aadhaar number is digits only; other IDs may end in letters.
  bool get last4Ok =>
      (docType == IdDocType.aadhaarMasked ? _digits4 : _last4).hasMatch(last4);

  bool get canSubmit =>
      !busy && docType != null && photoPath != null && last4Ok;

  IdVerifyState copyWith({
    IdVerifyStatus? status,
    Verification? verification,
    IdDocType? Function()? docType,
    String? last4,
    String? Function()? photoPath,
    bool? busy,
    Failure? Function()? failure,
  }) {
    return IdVerifyState(
      status: status ?? this.status,
      verification: verification ?? this.verification,
      docType: docType != null ? docType() : this.docType,
      last4: last4 ?? this.last4,
      photoPath: photoPath != null ? photoPath() : this.photoPath,
      busy: busy ?? this.busy,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    verification,
    docType,
    last4,
    photoPath,
    busy,
    failure,
  ];
}
