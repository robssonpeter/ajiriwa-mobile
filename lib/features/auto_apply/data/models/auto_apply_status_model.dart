import '../../domain/entities/auto_apply_status.dart';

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
  });

  factory AutoApplyConfigModel.fromJson(Map<String, dynamic> json) {
    return AutoApplyConfigModel(
      enabled: json['enabled'] == true || json['enabled'] == 1,
      maxApplicationsPerDay: (json['max_applications_per_day'] as num?)?.toInt() ?? 5,
      minMatchPercentage: (json['min_match_percentage'] as num?)?.toInt() ?? 50,
      applyToRemoteOnly: json['apply_to_remote_only'] == true || json['apply_to_remote_only'] == 1,
      preferredJobTitles: _strings(json['preferred_job_titles']),
      preferredLocations: _strings(json['preferred_locations']),
    );
  }
}

/// JSON parsing for [AutoApplyStatus] (GET /auto-apply).
class AutoApplyStatusModel extends AutoApplyStatus {
  const AutoApplyStatusModel({
    required super.config,
    required super.canAutoApply,
    required super.stats,
    required super.recent,
  });

  factory AutoApplyStatusModel.fromJson(Map<String, dynamic> json) {
    final stats = (json['stats'] as Map<String, dynamic>?) ?? const {};
    final recent = (json['recent_applications'] as List<dynamic>?) ?? const [];

    return AutoApplyStatusModel(
      config: AutoApplyConfigModel.fromJson(json['settings'] as Map<String, dynamic>),
      canAutoApply: json['can_auto_apply'] == true,
      stats: AutoApplyStats(
        appliedToday: (stats['applied_today'] as num?)?.toInt() ?? 0,
        appliedLast7Days: (stats['applied_last_7_days'] as num?)?.toInt() ?? 0,
        appliedTotal: (stats['applied_total'] as num?)?.toInt() ?? 0,
      ),
      recent: recent.map((e) => _job(e as Map<String, dynamic>)).toList(),
    );
  }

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
