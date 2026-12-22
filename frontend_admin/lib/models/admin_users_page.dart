import 'auth_user.dart';

class AdminUsersPage {
  const AdminUsersPage({
    required this.users,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.nextPageUrl,
    required this.prevPageUrl,
  });

  final List<AuthUser> users;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  factory AdminUsersPage.fromJson(Map<String, dynamic> json) {
    final rawUsers = json['data'];
    final rawMeta = json['meta'];
    final rawLinks = json['links'];
    if (rawUsers is! List || rawMeta is! Map || rawLinks is! Map) {
      throw const FormatException('Users page response is invalid.');
    }

    final users = rawUsers.map((item) {
      if (item is! Map) {
        throw const FormatException('User entry is invalid.');
      }
      return AuthUser.fromJson(Map<String, dynamic>.from(item));
    }).toList();
    final meta = Map<String, dynamic>.from(rawMeta);
    final links = Map<String, dynamic>.from(rawLinks);

    return AdminUsersPage(
      users: users,
      currentPage: _readInteger(meta['current_page'], 'current_page'),
      lastPage: _readInteger(meta['last_page'], 'last_page'),
      perPage: _readInteger(meta['per_page'], 'per_page'),
      total: _readInteger(meta['total'], 'total'),
      nextPageUrl: _readOptionalText(links['next'], 'next'),
      prevPageUrl: _readOptionalText(links['prev'], 'prev'),
    );
  }
}

int _readInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Users page $fieldName is invalid.');
  }
  return parsed;
}

String? _readOptionalText(Object? value, String fieldName) {
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('Users page $fieldName is invalid.');
  }
  return value;
}
