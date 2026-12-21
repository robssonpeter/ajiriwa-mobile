import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/app_notification.dart';

abstract class NotificationDataSource {
  Future<NotificationPage> getPage(int page);

  Future<void> markRead(String id);

  Future<void> markAllRead();
}

class NotificationDataSourceImpl implements NotificationDataSource {
  static const _perPage = 20;

  final ApiClient apiClient;

  NotificationDataSourceImpl({required this.apiClient});

  @override
  Future<NotificationPage> getPage(int page) async {
    try {
      final response = await apiClient.get('/notifications', queryParameters: {
        'page': page,
        'per_page': _perPage,
      });
      if (response == null) throw ServerException('Empty response');
      final json = response as Map<String, dynamic>;
      final rows = (json['data'] as List<dynamic>? ?? const []);
      return NotificationPage(
        items: rows.map((e) => _parse(e as Map<String, dynamic>)).toList(),
        hasMore: json['next_page_url'] != null,
      );
    } catch (e, st) {
      appLogger.e('NotificationDataSource.getPage', error: e, stackTrace: st);
      if (e is ServerException || e is AuthException) rethrow;
      throw ServerException('Failed to load notifications: ${e.runtimeType}');
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await apiClient.post('/notifications/$id/read');
    } catch (e, st) {
      appLogger.e('NotificationDataSource.markRead', error: e, stackTrace: st);
      if (e is ServerException || e is AuthException) rethrow;
      throw ServerException('Failed to update notification: ${e.runtimeType}');
    }
  }

  @override
  Future<void> markAllRead() async {
    try {
      await apiClient.post('/notifications/read-all');
    } catch (e, st) {
      appLogger.e('NotificationDataSource.markAllRead', error: e, stackTrace: st);
      if (e is ServerException || e is AuthException) rethrow;
      throw ServerException('Failed to update notifications: ${e.runtimeType}');
    }
  }

  AppNotification _parse(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final type = json['type'] as String?;

    String text(String key) => (data[key] ?? '').toString().trim();

    final title = text('title').isNotEmpty ? text('title') : _titleFromClass(type);
    final message = [text('message'), text('summary'), text('body')].firstWhere((e) => e.isNotEmpty, orElse: () => '');

    int? number(String key) => int.tryParse((data[key] ?? '').toString());
    final url = [text('action_url'), text('url')].firstWhere((e) => e.isNotEmpty, orElse: () => '');
    final slug = [text('job_slug'), text('slug')].firstWhere((e) => e.isNotEmpty, orElse: () => '');

    return AppNotification(
      id: json['id'].toString(),
      title: title,
      message: message,
      kind: text('type').isEmpty ? null : text('type'),
      actionUrl: url.isEmpty ? null : url,
      applicationId: number('application_id'),
      jobId: number('job_id'),
      jobSlug: slug.isEmpty ? null : slug,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
      read: json['read_at'] != null,
    );
  }

  /// `App\Notifications\InterviewScheduledNotice` -> `Interview Scheduled Notice`
  String _titleFromClass(String? type) {
    final name = (type ?? '').split(r'\').last;
    if (name.isEmpty) return 'Notification';
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])'), (_) => ' ');
  }
}
