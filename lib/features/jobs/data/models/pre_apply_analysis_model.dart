import '../../domain/entities/pre_apply_analysis.dart';

class PreApplyAnalysisModel extends PreApplyAnalysis {
  const PreApplyAnalysisModel({
    super.id,
    required super.score,
    required super.screeningSummary,
    required super.matchedKeywords,
    required super.missingKeywords,
    required super.rankingScore,
    required super.shortlistLikelihood,
    required super.shortlistReasoning,
    required super.improvementTips,
    required super.pros,
    required super.cons,
    required super.recommendation,
    super.draftId,
    super.fixes,
    super.cantFix,
    super.previousScore,
    super.locked,
    super.analyzedAt,
    super.freeRechecksLeft,
    super.unlimitedRechecks,
  });

  factory PreApplyAnalysisModel.fromJson(Map<String, dynamic> json) {
    final analysis = json['analysis'] as Map<String, dynamic>? ?? json;
    final analysisData = analysis['analysis_data'] as Map<String, dynamic>? ?? {};

    return PreApplyAnalysisModel(
      id: analysis['id'],
      draftId: json['draft_id'],
      score: analysis['screening_score'] ?? 0,
      screeningSummary: analysis['screening_summary'] ?? '',
      matchedKeywords: _toStringList(analysis['matched_keywords']),
      missingKeywords: _toStringList(analysis['missing_keywords']),
      rankingScore: analysis['ranking_score'] ?? 0,
      shortlistLikelihood:
          analysisData['shortlist_likelihood'] ?? analysis['shortlist_likelihood'] ?? 'Medium',
      shortlistReasoning:
          analysisData['shortlist_reasoning'] ?? analysis['shortlist_reasoning'] ?? '',
      improvementTips:
          _toStringList(analysisData['improvement_tips'] ?? analysis['improvement_tips']),
      pros: _toStringList(analysisData['pros']),
      cons: _toStringList(analysisData['cons']),
      recommendation: analysisData['recommendation'] ?? 'Moderate',
      fixes: [
        for (final f in (analysis['fixes'] is List ? analysis['fixes'] as List : const []))
          if (f is Map && f['id'] != null)
            AnalysisFix(
              id: '${f['id']}',
              target: '${f['target'] ?? ''}',
              title: '${f['title'] ?? ''}',
              why: '${f['why'] ?? ''}',
              action: '${f['action'] ?? 'replace'}',
              before: '${f['before'] ?? ''}',
              after: '${f['after'] ?? ''}',
              screeningId: f['screening_id'] is num ? (f['screening_id'] as num).toInt() : int.tryParse('${f['screening_id'] ?? ''}'),
              applied: f['applied'] == true,
              appliedText: (f['applied_text'] ?? '').toString().trim().isEmpty ? null : f['applied_text'].toString(),
              locked: f['locked'] == true,
              impact: f['impact'] is num ? (f['impact'] as num).toInt() : null,
            ),
      ],
      cantFix: [
        for (final g in (analysis['cant_fix'] is List ? analysis['cant_fix'] as List : const []))
          if (g is Map && (g['gap'] ?? '').toString().isNotEmpty)
            AnalysisGap(gap: '${g['gap']}', howToHandle: '${g['how_to_handle'] ?? ''}'),
      ],
      previousScore: analysis['previous_score'] is num ? (analysis['previous_score'] as num).toInt() : null,
      locked: analysis['locked'] == true,
      analyzedAt: DateTime.tryParse('${json['analyzed_at'] ?? ''}')?.toLocal(),
      freeRechecksLeft: analysis['free_rechecks_left'] is num ? (analysis['free_rechecks_left'] as num).toInt() : null,
      unlimitedRechecks: analysis['unlimited_rechecks'] == true,
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  PreApplyAnalysis toEntity() => this;
}
