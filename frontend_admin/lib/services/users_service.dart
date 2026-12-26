import '../models/admin_users_page.dart';
import 'api_client.dart';

class UsersService {
  const UsersService(this._apiClient);

  final ApiClient _apiClient;

  Future<AdminUsersPage> getUsers({
    required int page,
    required String search,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};
    if (search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final response = await _apiClient.get(
      '/admin/users',
      queryParameters: queryParameters,
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Users response is invalid.');
    }
    return AdminUsersPage.fromJson(Map<String, dynamic>.from(body));
  }

  Future<double> addFunds({required int userId, required double amount}) async {
    final response = await _apiClient.patch(
      '/admin/users/$userId/wallet',
      data: {'amount': amount},
    );
    final body = response.data;
    if (body is! Map || body['wallet'] is! Map) {
      throw const FormatException('Wallet funding response is invalid.');
    }

    final wallet = Map<String, dynamic>.from(body['wallet'] as Map);
    final rawBalance = wallet['balance'];
    final balance = rawBalance is num
        ? rawBalance.toDouble()
        : double.tryParse(rawBalance?.toString() ?? '');
    if (balance == null) {
      throw const FormatException('Wallet balance is invalid.');
    }
    return balance;
  }
}
