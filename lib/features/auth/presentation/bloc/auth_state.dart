part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Which step of the sign-in flow the login screen is on.
enum OtpStage { phone, code }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.stage = OtpStage.phone,
    this.phone = '',
    this.submitting = false,
    this.isNewUser = false,
    this.devCode,
    this.failure,
    this.notificationId = 0,
  });

  final AuthStatus status;
  final AuthUser? user;
  final OtpStage stage;
  final String phone;
  final bool submitting;
  final bool isNewUser;

  /// The dev-echo OTP, shown only when the backend runs in dev mode.
  final String? devCode;

  /// One-shot error for a `BlocListener`; [notificationId] changes each time.
  final Failure? failure;
  final int notificationId;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? Function()? user,
    OtpStage? stage,
    String? phone,
    bool? submitting,
    bool? isNewUser,
    String? Function()? devCode,
    Failure? Function()? failure,
    int? notificationId,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user != null ? user() : this.user,
      stage: stage ?? this.stage,
      phone: phone ?? this.phone,
      submitting: submitting ?? this.submitting,
      isNewUser: isNewUser ?? this.isNewUser,
      devCode: devCode != null ? devCode() : this.devCode,
      failure: failure != null ? failure() : this.failure,
      notificationId: notificationId ?? this.notificationId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    stage,
    phone,
    submitting,
    isNewUser,
    devCode,
    failure,
    notificationId,
  ];
}
