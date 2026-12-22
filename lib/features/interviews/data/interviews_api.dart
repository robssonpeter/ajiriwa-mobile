import '../../../core/network/api_client.dart';
import '../domain/interview.dart';

/// The candidate's interviews (GET /interviews), confirming attendance, and preparation tips.
class InterviewsApi {
  final ApiClient apiClient;

  InterviewsApi({required this.apiClient});

  Future<List<Interview>> load() async {
    final response = await apiClient.get('/interviews');
    final list = response is List ? response : const [];

    final interviews = <Interview>[];
    for (final item in list) {
      if (item is! Map) continue;
      try {
        interviews.add(Interview.fromJson(Map<String, dynamic>.from(item)));
      } catch (_) {
        // One odd entry should not hide the rest.
      }
    }
    return interviews;
  }

  /// Tells Ajiriwa and the employer that the candidate will attend.
  Future<void> confirm(int applicationId) async {
    await apiClient.post('/applications/$applicationId/confirm-interview');
  }

  /// Preparation tips; the server keeps them once made, [refresh] asks for new ones.
  Future<InterviewPrep> prep(String interviewId, {bool refresh = false}) async {
    final response = await apiClient.post('/interviews/$interviewId/prep',
        data: {if (refresh) 'refresh': true});
    return InterviewPrep.fromJson(response);
  }
}
