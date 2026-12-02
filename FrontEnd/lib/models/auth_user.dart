class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    this.role,
  });

  final int id;
  final String name;
  final String username;
  final String phone;
  final String? role;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    return AuthUser(
      id: id is int ? id : int.parse(id.toString()),
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: json['role']?.toString(),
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
