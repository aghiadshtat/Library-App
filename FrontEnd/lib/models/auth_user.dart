
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    this.role,
    this.balance = 0.0,
    this.address,
    this.phoneVerifiedAt,
  });

  final int id;
  final String name;
  final String username;
  final String phone;
  final String? role;
  final double balance;
  final String? address;
  final String? phoneVerifiedAt;

  bool get isPhoneVerified => phoneVerifiedAt != null;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rawBalance = json['balance'];

    return AuthUser(
      id: id is int ? id : int.parse(id.toString()),
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: json['role']?.toString(),
      balance: double.tryParse(rawBalance?.toString() ?? '') ?? 0.0,
      address: json['address'] as String?,
      phoneVerifiedAt: json['phone_verified_at']?.toString(),
    );
  }
}

class AuthSession {
  const AuthSession({required this.user, required this.token});

  final AuthUser user;
  final String token;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
    );
  }
}
