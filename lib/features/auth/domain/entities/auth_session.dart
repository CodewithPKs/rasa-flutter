import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// The result of a successful OTP verification: the tokens plus the user, and
/// whether this phone just created its account.
class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.isNewUser,
  });

  final String accessToken;
  final String refreshToken;
  final AuthUser user;
  final bool isNewUser;

  @override
  List<Object?> get props => [accessToken, refreshToken, user, isNewUser];
}
