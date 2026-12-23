import '../../../core/network/api_client.dart';

/// Which stage the server is at while it writes a cover letter. Cosmetic: a failed poll is ignored.
class CoverLetterProgressApi {
  final ApiClient apiClient;

  CoverLetterProgressApi({required this.apiClient});

  /// reading, drafting, polishing, checking or fixing; null when unknown.
  Future<String?> stage(String progressId) async {
    try {
      final response = await apiClient.get('/cover-letter/progress', queryParameters: {'id': progressId});
      final stage = response is Map ? response['stage'] : null;
      return stage is String ? stage : null;
    } catch (_) {
      return null;
    }
  }
}
