import '../../domain/entities/auth_session.dart';
import 'auth_user_model.dart';

/// Maps the `/auth/otp/verify` response: `{ accessToken, refreshToken,
/// isNewUser, user }`.
class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.refreshToken,
    required this.isNewUser,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final bool isNewUser;
  final AuthUserModel user;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      accessToken: (json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      isNewUser: json['isNewUser'] == true,
      user: AuthUserModel.fromJson(
        (json['user'] as Map<String, dynamic>? ?? const {}),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'isNewUser': isNewUser,
    'user': user.toJson(),
  };

  factory AuthSessionModel.fromEntity(AuthSession entity) => AuthSessionModel(
    accessToken: entity.accessToken,
    refreshToken: entity.refreshToken,
    isNewUser: entity.isNewUser,
    user: AuthUserModel.fromEntity(entity.user),
  );

  AuthSession toEntity() => AuthSession(
    accessToken: accessToken,
    refreshToken: refreshToken,
    isNewUser: isNewUser,
    user: user.toEntity(),
  );
}
