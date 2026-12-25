import '../../domain/entities/auto_apply_status.dart';

bool _flag(dynamic value) => value == true || value == 1;

List<String> _strings(dynamic value) =>
    value is List ? value.map((e) => e.toString()).toList() : <String>[];

/// JSON parsing for [AutoApplyConfig].
class AutoApplyConfigModel extends AutoApplyConfig {
  const AutoApplyConfigModel({
    required super.enabled,
    required super.maxApplicationsPerDay,
    required super.minMatchPercentage,
    required super.applyToRemoteOnly,
    required super.preferredJobTitles,
    required super.preferredLocations,
    required super.preferredIndustries,
    required super.excludedCompanies,
    required super.keywords,
    required super.excludedKeywords,
    required super.coverLetterInstructions,
    required super.optimizeCv,
    required super.sendFollowUp,
    required super.followUpDays,
  });

  factory AutoApplyConfigModel.fromJson(Map<String, dynamic> json) {
    return AutoApplyConfigModel(
      enabled: _flag(json['enabled']),
      maxApplicationsPerDay: (json['max_applications_per_day'] as num?)?.toInt() ?? 5,
      minMatchPercentage: (json['min_match_percentage'] as num?)?.toInt() ?? 50,
      applyToRemoteOnly: _flag(json['apply_to_remote_only']),
      preferredJobTitles: _strings(json['preferred_job_titles']),
      preferredLocations: _strings(json['preferred_locations']),
      preferredIndustries: _strings(json['preferred_industries']),
      excludedCompanies: _strings(json['excluded_companies']),
      keywords: _strings(json['keywords']),
      excludedKeywords: _strings(json['excluded_keywords']),
      coverLetterInstructions: json['cover_letter_instructions'] as String? ?? '',
      optimizeCv: _flag(json['optimize_cv']),
      sendFollowUp: _flag(json['send_follow_up']),
      followUpDays: (json['follow_up_days'] as num?)?.toInt() ?? 7,
    );
  }
}

/// JSON parsing for [AutoApplyStatus] (GET /auto-apply).
class AutoApplyStatusModel extends AutoApplyStatus {
  const AutoApplyStatusModel({
    required super.config,
    required super.canAutoApply,
    required super.canOptimizeCv,
    required super.setupCompleted,
    required super.stats,
    required super.recent,
    super.queue,
    super.queueTotal,
    super.remainingToday,
    super.nextRunAt,
    super.days,
  });

  factory AutoApplyStatusModel.fromJson(Map<String, dynamic> json) {
    final stats = (json['stats'] as Map<String, dynamic>?) ?? const {};
    final recent = (json['recent_applications'] as List<dynamic>?) ?? const [];

    return AutoApplyStatusModel(
      config: AutoApplyConfigModel.fromJson(json['settings'] as Map<String, dynamic>),
      canAutoApply: json['can_auto_apply'] == true,
      canOptimizeCv: json['can_optimize_cv'] == true,
      setupCompleted: json['setup_completed'] == true,
      stats: AutoApplyStats(
        appliedToday: (stats['applied_today'] as num?)?.toInt() ?? 0,
        appliedLast7Days: (stats['applied_last_7_days'] as num?)?.toInt() ?? 0,
        appliedTotal: (stats['applied_total'] as num?)?.toInt() ?? 0,
      ),
      recent: recent.map((e) => _job(e as Map<String, dynamic>)).toList(),
      queue: ((json['queue'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((q) => QueuedJob(
                jobId: (q['job_id'] as num).toInt(),
                slug: q['slug'] as String? ?? '',
                title: q['title'] as String? ?? '',
                company: q['company'] as String?,
                location: q['location'] as String?,
                matchPercentage: q['match_percentage'] as num?,
                deadline: DateTime.tryParse('${q['deadline'] ?? ''}'),
              ))
          .toList(),
      queueTotal: (json['queue_total'] as num?)?.toInt() ?? 0,
      remainingToday: (json['remaining_today'] as num?)?.toInt() ?? 0,
      nextRunAt: DateTime.tryParse('${json['next_run_at'] ?? ''}')?.toLocal(),
      days: ((json['days'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((d) => DayCount(DateTime.tryParse('${d['date']}') ?? DateTime.now(), (d['count'] as num?)?.toInt() ?? 0))
          .toList(),
    );
  }

  /// One applied job (also used for GET /auto-apply/applied?date=).
  static AutoAppliedJob job(Map<String, dynamic> json) => _job(json);

  static AutoAppliedJob _job(Map<String, dynamic> json) {
    return AutoAppliedJob(
      jobId: (json['job_id'] as num).toInt(),
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      company: json['company'] as String?,
      location: json['location'] as String?,
      matchPercentage: json['match_percentage'] as num?,
      appliedAt: DateTime.tryParse(json['applied_at'] as String? ?? '')?.toLocal(),
      applicationId: (json['application_id'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'sent',
    );
  }
}
