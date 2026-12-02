part of 'privacy_bloc.dart';

enum PrivacyStatus { initial, loading, ready, failure }

/// What the last action ended with, for a SnackBar.
enum PrivacyNotice { none, failed, contactsHidden, contactsCleared }

class PrivacyState extends Equatable {
  const PrivacyState({
    this.status = PrivacyStatus.initial,
    this.settings = const PrivacySettings(),
    this.failure,
    this.saving = const {},
    this.contactsBusy = false,
    this.notice = PrivacyNotice.none,
    this.noticeFailure,
    this.noticeTick = 0,
  });

  final PrivacyStatus status;
  final PrivacySettings settings;

  /// Why the screen could not load.
  final Failure? failure;

  /// Switches whose change is on its way to the server.
  final Set<PrivacySwitch> saving;
  final bool contactsBusy;

  /// One-shot outcome; [noticeTick] changes every time.
  final PrivacyNotice notice;
  final Failure? noticeFailure;
  final int noticeTick;

  PrivacyState copyWith({
    PrivacyStatus? status,
    PrivacySettings? settings,
    Failure? Function()? failure,
    Set<PrivacySwitch>? saving,
    bool? contactsBusy,
    PrivacyNotice? notice,
    Failure? Function()? noticeFailure,
    int? noticeTick,
  }) {
    return PrivacyState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      failure: failure != null ? failure() : this.failure,
      saving: saving ?? this.saving,
      contactsBusy: contactsBusy ?? this.contactsBusy,
      notice: notice ?? this.notice,
      noticeFailure: noticeFailure != null
          ? noticeFailure()
          : this.noticeFailure,
      noticeTick: noticeTick ?? this.noticeTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    settings,
    failure,
    saving,
    contactsBusy,
    notice,
    noticeFailure,
    noticeTick,
  ];
}
