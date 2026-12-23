import '../domain/interview_invite.dart';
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

  /// Interview times an employer offered, waiting for the candidate to choose one. An older server
  /// that does not know this yet answers with an error: that is "none", not a broken screen.
  Future<List<InterviewInvite>> invites() async {
    try {
      final response = await apiClient.get('/interview-invites');
      final invites = <InterviewInvite>[];
      for (final item in response is List ? response : const []) {
        if (item is! Map) continue;
        try {
          invites.add(InterviewInvite.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {
          // one odd invite should not hide the rest
        }
      }
      return invites;
    } catch (_) {
      return const [];
    }
  }

  /// Chooses one of an invite's times. Throws with the server's reason if it is no longer possible.
  Future<void> book(String token, int slotIndex) async {
    await apiClient.post('/interview-invites/$token/book', data: {'slot_index': slotIndex});
  }

  /// Tells Ajiriwa and the employer that the candidate will attend.
  Future<void> confirm(int applicationId) async {
    await apiClient.post('/applications/$applicationId/confirm-interview');
  }

  /// Tells the employer the candidate cannot attend (with an optional reason) and stops the reminders.
  Future<void> decline(int applicationId, {String? reason}) async {
    await apiClient.post('/applications/$applicationId/decline-interview', data: {
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }

  /// Preparation tips; the server keeps them once made, [refresh] asks for new ones.
  Future<InterviewPrep> prep(String interviewId, {bool refresh = false}) async {
    final response = await apiClient.post('/interviews/$interviewId/prep',
        data: {if (refresh) 'refresh': true});
    return InterviewPrep.fromJson(response);
  }
}
