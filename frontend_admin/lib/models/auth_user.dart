class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    this.address,
    this.balance,
    // required this.role,
  });

  final int id;
  final String name;
  final String username;
  final String phone;
  final String? address;
  final double? balance;
  // final String role;

  // bool get isAdmin => role == 'admin';

  AuthUser copyWith({double? balance}) => AuthUser(
    id: id,
    name: name,
    username: username,
    phone: phone,
    address: address,
    balance: balance ?? this.balance,
  );

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId is! int) {
      throw const FormatException('User ID is not an integer.');
    }
    final id = rawId;
    final rawBalance = json['balance'];
    final balance = rawBalance == null
        ? null
        : rawBalance is num
        ? rawBalance.toDouble()
        : double.tryParse(rawBalance.toString());

    if (balance == null && rawBalance != null) {
      throw const FormatException('User balance is invalid.');
    }

    final rawAddress = json['address'];
    if (rawAddress != null && rawAddress is! String) {
      throw const FormatException('User address is invalid.');
    }

    return AuthUser(
      id: id,
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: rawAddress as String?,
      balance: balance,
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
