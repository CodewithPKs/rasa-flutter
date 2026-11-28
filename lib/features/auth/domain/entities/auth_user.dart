import 'package:equatable/equatable.dart';

/// The signed-in account. Lean on purpose — dating and partner details load
/// from their own features.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.phone,
    required this.roles,
    this.city = '',
    this.coins = 0,
    this.isPlus = false,
  });

  final String id;
  final String phone;
  final List<String> roles;
  final String city;
  final int coins;
  final bool isPlus;

  bool get isPartner => roles.contains('partner');

  @override
  List<Object?> get props => [id, phone, roles, city, coins, isPlus];
}
