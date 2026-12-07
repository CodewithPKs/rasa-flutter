part of 'safety_center_bloc.dart';

enum SafetyCenterStatus { initial, loading, ready }

/// idle → (held) locating → ready (the SOS sheet with every way to get help).
enum SosPhase { idle, locating, ready }

class SafetyCenterState extends Equatable {
  const SafetyCenterState({
    this.status = SafetyCenterStatus.initial,
    this.contacts = const [],
    this.sosPhase = SosPhase.idle,
    this.location,
    this.receipt,
    this.logged = false,
    this.launchFailedTick = 0,
    this.launchFailedNumber,
  });

  final SafetyCenterStatus status;
  final List<TrustedContact> contacts;
  final SosPhase sosPhase;
  final SosLocation? location;
  final SosReceipt? receipt;

  /// The server recorded the SOS for head office.
  final bool logged;

  /// One-shot: another app (dialer, SMS) could not be opened.
  final int launchFailedTick;
  final String? launchFailedNumber;

  SafetyCenterState copyWith({
    SafetyCenterStatus? status,
    List<TrustedContact>? contacts,
    SosPhase? sosPhase,
    SosLocation? Function()? location,
    SosReceipt? Function()? receipt,
    bool? logged,
    int? launchFailedTick,
    String? Function()? launchFailedNumber,
  }) {
    return SafetyCenterState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      sosPhase: sosPhase ?? this.sosPhase,
      location: location != null ? location() : this.location,
      receipt: receipt != null ? receipt() : this.receipt,
      logged: logged ?? this.logged,
      launchFailedTick: launchFailedTick ?? this.launchFailedTick,
      launchFailedNumber: launchFailedNumber != null
          ? launchFailedNumber()
          : this.launchFailedNumber,
    );
  }

  @override
  List<Object?> get props => [
    status,
    contacts,
    sosPhase,
    location,
    receipt,
    logged,
    launchFailedTick,
    launchFailedNumber,
  ];
}
