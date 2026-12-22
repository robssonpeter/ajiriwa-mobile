import '../../../core/network/api_client.dart';
import '../domain/cv_draft.dart';

/// The server's CV writer: build (with clarification rounds), save to the profile, activate.
class CvAssistantApi {
  final ApiClient apiClient;

  CvAssistantApi({required this.apiClient});

  /// Writing takes the AI up to a minute or so.
  static const _writing = Duration(seconds: 150);

  Future<CvBuildResult> build(
    int candidateId,
    CvDraft draft, {
    Map<String, String> answers = const {},
    int round = 0,
    bool stopQuestions = false,
  }) async {
    final response = await apiClient.post(
      '/cv-assistant/build',
      data: {
        'form_data': draft.toFormData(),
        'candidate_id': candidateId,
        'type': 'keep',
        'from_assistant': true,
        'clarification_count': round,
        if (answers.isNotEmpty) 'clarification_answers': answers,
        if (stopQuestions) 'stop_clarifications': true,
      },
      receiveTimeout: _writing,
    );
    if (response is! Map) throw Exception('Failed to process form data');
    return CvBuildResult.fromJson(Map<String, dynamic>.from(response));
  }

  /// What the profile already knows (phone, address, title...), to prefill the form. Null if unavailable.
  Future<PersonalPrefill?> prefill() async {
    try {
      final response = await apiClient.get('/my-resume/edit/personal');
      final data = response is Map ? response['data'] : null;
      return PersonalPrefill.fromJson(data is Map ? data['personal'] : null);
    } catch (_) {
      return null;
    }
  }

  /// Puts the written CV on the profile. It is a draft until the user has a plan with the assistant.
  Future<CvSaveResult> save(int candidateId, WrittenCv cv) async {
    final response = await apiClient.post(
      '/cv-assistant/save',
      data: {
        'cv_data': cv.data,
        'candidate_id': candidateId,
        'from_assistant': true,
        'cv_generated_by': 'platform_ai'
      },
    );
    final isDraft = response is Map && response['is_assistant_draft'] == true;
    return CvSaveResult(isDraft: isDraft);
  }
}
