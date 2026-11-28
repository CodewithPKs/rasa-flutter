import '../../domain/entities/auth_user.dart';

class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.phone,
    required this.roles,
    required this.city,
    required this.coins,
    required this.isPlus,
  });

  final String id;
  final String phone;
  final List<String> roles;
  final String city;
  final int coins;
  final bool isPlus;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      roles: (json['roles'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      city: (json['city'] ?? '').toString(),
      coins: (json['coins'] as num? ?? 0).toInt(),
      isPlus: json['isPlus'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'roles': roles,
    'city': city,
    'coins': coins,
    'isPlus': isPlus,
  };

  factory AuthUserModel.fromEntity(AuthUser entity) => AuthUserModel(
    id: entity.id,
    phone: entity.phone,
    roles: entity.roles,
    city: entity.city,
    coins: entity.coins,
    isPlus: entity.isPlus,
  );

  AuthUser toEntity() => AuthUser(
    id: id,
    phone: phone,
    roles: roles,
    city: city,
    coins: coins,
    isPlus: isPlus,
  );
}
