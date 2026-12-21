import '../../../core/error/exceptions.dart';
import '../../../core/network/api_client.dart';

/// Which kinds of notification the user wants pushed to their phone (GET/PUT
/// `/notification-preferences`). Keys: `job_alerts`, `application_updates`, `messages`.
class NotificationPreferencesApi {
  final ApiClient apiClient;

  NotificationPreferencesApi({required this.apiClient});

  Future<Map<String, bool>> load() async {
    final response = await apiClient.get('/notification-preferences');
    return _parse(response);
  }

  Future<Map<String, bool>> save(Map<String, bool> values) async {
    final response = await apiClient.put('/notification-preferences', data: values);
    return _parse(response);
  }

  Map<String, bool> _parse(dynamic response) {
    if (response is! Map) throw ServerException('Unexpected response');
    return response.map((key, value) => MapEntry(key.toString(), value == true || value == 1));
  }
}
