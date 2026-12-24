import '../../domain/entities/cv_optimization.dart';

class CvOptimizationModel extends CvOptimization {
  const CvOptimizationModel({
    required super.id,
    required super.jobId,
    required super.candidateId,
    required super.status,
    required super.version,
    super.jobTitle,
    super.companyName,
    super.content,
    super.pdfUrl,
    super.pdfStatus,
    super.refinementInstruction,
    required super.createdAt,
    super.progressMessage,
    super.progressPercent,
    super.errorMessage,
    super.matchScore,
  });

  /// Reads the server's CvJobOptimization: the profile it was made from is `base_cv_id` (requiring
  /// `candidate_id` made every reply fail to parse, so creating one showed "something went wrong"),
  /// and the focus the user asked for is inside `user_inputs`.
  factory CvOptimizationModel.fromJson(Map<String, dynamic> json) {
    int? asInt(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
    final inputs = json['user_inputs'] is Map ? json['user_inputs'] as Map : const {};
    final job = json['job'] is Map ? json['job'] as Map : const {};
    final company = job['company'] is Map ? job['company'] as Map : const {};
    final created = DateTime.tryParse('${json['created_at'] ?? ''}');
    final score = double.tryParse('${json['match_score'] ?? ''}');

    return CvOptimizationModel(
      id: asInt(json['id']) ?? 0,
      jobId: asInt(json['job_id']) ?? 0,
      candidateId: asInt(json['base_cv_id'] ?? json['candidate_id']) ?? 0,
      status: json['status'] as String? ?? 'pending',
      version: asInt(json['version']) ?? 1,
      jobTitle: job['title'] as String?,
      companyName: company['name'] as String?,
      content: json['content'] is Map<String, dynamic> ? json['content'] as Map<String, dynamic> : null,
      pdfUrl: json['pdf_url'] as String?,
      pdfStatus: json['pdf_status'] as String?,
      refinementInstruction: (inputs['refinement_instruction'] ?? json['refinement_instruction']) as String?,
      createdAt: created ?? DateTime.now(),
      progressMessage: json['progress_message'] as String?,
      progressPercent: asInt(json['progress_percent']),
      errorMessage: json['error_message'] as String?,
      matchScore: score,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'job_id': jobId,
        'candidate_id': candidateId,
        'status': status,
        'version': version,
        'pdf_url': pdfUrl,
        'pdf_status': pdfStatus,
        'refinement_instruction': refinementInstruction,
        'created_at': createdAt.toIso8601String(),
      };
}
