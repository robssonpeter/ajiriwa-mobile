import '../../../core/network/api_client.dart';

/// The letter being written for a job, kept on the server (as the website does) so the form is
/// filled in when the person comes back. A draft is a convenience: a failure here never stops the
/// apply form, so both calls swallow errors.
class DraftApplicationApi {
  final ApiClient apiClient;

  DraftApplicationApi({required this.apiClient});

  /// The saved cover letter for [jobId], or null when there is none.
  Future<String?> coverLetter(int jobId) async {
    try {
      final response = await apiClient.get('/draft-application', queryParameters: {'job_id': jobId});
      if (response is Map) {
        final letter = response['cover_letter'];
        if (letter is String && letter.replaceAll(RegExp(r'<[^>]*>'), '').trim().isNotEmpty) return letter;
      }
    } catch (_) {
      // No draft, or it could not be read: start with an empty editor.
    }
    return null;
  }

  /// Keeps [html] as the draft cover letter for [jobId]. The server ignores an empty letter.
  Future<void> saveCoverLetter(int jobId, String html) async {
    try {
      await apiClient.post('/draft-application/cover-letter', data: {'job_id': jobId, 'cover_letter': html});
    } catch (_) {
      // Saved next time the letter changes.
    }
  }
}
