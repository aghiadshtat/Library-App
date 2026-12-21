class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    // required this.role,
  });

  final int id;
  final String name;
  final String username;
  final String phone;
  // final String role;

  // bool get isAdmin => role == 'admin';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId is! int) {
      throw const FormatException('User ID is not an integer.');
    }
    final id = rawId;

    return AuthUser(
      id: id,
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      // role: json['role']?.toString() ?? '',
    );
  }

}
class AuthSession {
  const AuthSession({required this.user, required this.token});

  final AuthUser user;
  final String token;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final rawToken = json['token'];
    if (rawUser is! Map || rawToken is! String || rawToken.isEmpty) {
      throw const FormatException('Authentication response is incomplete.');
    }

    return AuthSession(
      user: AuthUser.fromJson(Map<String, dynamic>.from(rawUser)),
      token: rawToken,
    );
  }
}

