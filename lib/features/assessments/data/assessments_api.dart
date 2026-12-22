import '../../../core/network/api_client.dart';
import '../domain/assessment.dart';

/// The candidate's assessment invitations, and taking one (start, auto-save, submit).
class AssessmentsApi {
  final ApiClient apiClient;

  AssessmentsApi({required this.apiClient});

  Future<List<AssessmentInvite>> list() async {
    final response = await apiClient.get('/assessments');
    final invites = <AssessmentInvite>[];
    for (final item in response is List ? response : const []) {
      if (item is! Map) continue;
      try {
        invites.add(AssessmentInvite.fromJson(Map<String, dynamic>.from(item)));
      } catch (_) {
        // One odd entry should not hide the rest.
      }
    }
    return invites;
  }

  Future<AssessmentInvite> details(String token) async {
    final response = await apiClient.get('/assessments/$token');
    return AssessmentInvite.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Starts the clock (or resumes a test already started).
  Future<AttemptPayload> start(String token) async {
    final response = await apiClient.post('/assessments/$token/start');
    return AttemptPayload.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Saves one answer. A result comes back instead if the time ran out meanwhile.
  Future<AttemptResult?> saveAnswer(String token, int questionId, {int? optionId, String? text}) async {
    final response = await apiClient.post('/assessments/$token/response', data: {
      'question_id': questionId,
      if (optionId != null) 'selected_option_id': optionId,
      if (text != null) 'response_text': text,
    });
    if (response is Map && response['completed'] == true) {
      return AttemptResult.fromJson(Map<String, dynamic>.from(response));
    }
    return null;
  }

  Future<AttemptResult> submit(String token) async {
    final response = await apiClient.post('/assessments/$token/submit');
    return AttemptResult.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// The app was left during the test. True when that was once too often and the test was ended.
  Future<bool> reportLeaving(String token) async {
    final response = await apiClient.post('/assessments/$token/violation', data: {'type': 'tab_switch'});
    return response is Map && response['auto_submitted'] == true;
  }
}
