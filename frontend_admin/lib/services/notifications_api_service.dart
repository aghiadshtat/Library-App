import '../models/app_notification.dart';
import 'api_client.dart';

class NotificationsApiService {
  const NotificationsApiService(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedNotifications> getNotifications({int page = 1}) async {
    final response = await _apiClient.get(
      '/notifications',
      queryParameters: {'page': page},
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Notifications response is invalid.');
    }
    return PaginatedNotifications.fromJson(Map<String, dynamic>.from(body));
  }

  Future<int> getUnreadCount() async {
    final response = await _apiClient.get('/notifications/unread-count');
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Unread notification count is invalid.');
    }
    final count = body['unread_count'];
    if (count is int && count >= 0) {
      return count;
    }
    final parsed = int.tryParse(count?.toString() ?? '');
    if (parsed == null || parsed < 0) {
      throw const FormatException('Unread notification count is invalid.');
    }
    return parsed;
  }

  Future<void> markAsRead(int id) async {
    await _apiClient.patch('/notifications/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _apiClient.patch('/notifications/read-all');
  }
}
