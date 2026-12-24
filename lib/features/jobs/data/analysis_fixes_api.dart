import '../../../core/error/exceptions.dart';
import '../../../core/network/api_client.dart';

/// What "Use this" on a suggested fix did.
class FixResult {
  final bool ok;
  final String? message;

  /// The job's CV copy a CV fix went into: the application sends that CV.
  final int? optimizationId;

  const FixResult({required this.ok, this.message, this.optimizationId});
}

/// "Use this" on a fix from the application analysis (POST /pre-apply-analysis/apply-fix): CV fixes
/// are written into the CV for this job on the server; others are applied in the app and recorded.
class AnalysisFixesApi {
  final ApiClient apiClient;

  AnalysisFixesApi({required this.apiClient});

  Future<FixResult> apply({required String jobSlug, required String fixId, String? text}) async {
    try {
      final response = await apiClient.post('/pre-apply-analysis/apply-fix', data: {
        'job_slug': jobSlug,
        'fix_id': fixId,
        if (text != null) 'text': text,
      });
      final map = response is Map ? response : const {};
      final id = map['optimization_id'];
      return FixResult(
        ok: map['ok'] != false,
        message: map['message'] as String?,
        optimizationId: id is num ? id.toInt() : int.tryParse('${id ?? ''}'),
      );
    } catch (e) {
      // The server's own reason ("Fill in the parts in [brackets] first"), not the error's type.
      return FixResult(ok: false, message: e is ServerException ? e.message : null);
    }
  }

  /// A missing keyword acted on: "skill" adds it to the skills (profile and the job's CV, which
  /// the analysis reads), "dismiss" is "I don't have this". Remembered for the job, also on re-check.
  Future<FixResult> keyword({required String jobSlug, required String keyword, required String choice}) async {
    try {
      final response = await apiClient.post('/pre-apply-analysis/keyword', data: {
        'job_slug': jobSlug,
        'keyword': keyword,
        'choice': choice,
      });
      final map = response is Map ? response : const {};
      return FixResult(ok: map['ok'] != false, message: map['message'] as String?);
    } catch (e) {
      return FixResult(ok: false, message: e is ServerException ? e.message : null);
    }
  }
}
