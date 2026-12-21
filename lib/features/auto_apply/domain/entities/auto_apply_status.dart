import 'package:equatable/equatable.dart';

import 'match_style.dart';

/// The candidate's Auto-Apply preferences.
class AutoApplyConfig extends Equatable {
  final bool enabled;
  final int maxApplicationsPerDay;
  final int minMatchPercentage;
  final bool applyToRemoteOnly;
  final List<String> preferredJobTitles;
  final List<String> preferredLocations;
  final List<String> preferredIndustries;
  final List<String> excludedCompanies;
  final List<String> keywords;
  final List<String> excludedKeywords;
  final String coverLetterInstructions;
  final bool optimizeCv;
  final bool sendFollowUp;
  final int followUpDays;

  const AutoApplyConfig({
    required this.enabled,
    required this.maxApplicationsPerDay,
    required this.minMatchPercentage,
    required this.applyToRemoteOnly,
    required this.preferredJobTitles,
    required this.preferredLocations,
    required this.preferredIndustries,
    required this.excludedCompanies,
    required this.keywords,
    required this.excludedKeywords,
    required this.coverLetterInstructions,
    required this.optimizeCv,
    required this.sendFollowUp,
    required this.followUpDays,
  });

  MatchStyle get matchStyle => MatchStyle.fromPercentage(minMatchPercentage);

  @override
  List<Object?> get props => [
        enabled,
        maxApplicationsPerDay,
        minMatchPercentage,
        applyToRemoteOnly,
        preferredJobTitles,
        preferredLocations,
        preferredIndustries,
        excludedCompanies,
        keywords,
        excludedKeywords,
        coverLetterInstructions,
        optimizeCv,
        sendFollowUp,
        followUpDays,
      ];
}

/// A partial settings update: only the non-null fields are sent.
class AutoApplyPatch extends Equatable {
  final bool? enabled;
  final int? maxApplicationsPerDay;
  final MatchStyle? matchStyle;
  final bool? applyToRemoteOnly;
  final List<String>? preferredJobTitles;
  final List<String>? preferredLocations;
  final List<String>? preferredIndustries;
  final List<String>? excludedCompanies;
  final List<String>? keywords;
  final List<String>? excludedKeywords;
  final String? coverLetterInstructions;
  final bool? optimizeCv;
  final bool? sendFollowUp;
  final int? followUpDays;

  const AutoApplyPatch({
    this.enabled,
    this.maxApplicationsPerDay,
    this.matchStyle,
    this.applyToRemoteOnly,
    this.preferredJobTitles,
    this.preferredLocations,
    this.preferredIndustries,
    this.excludedCompanies,
    this.keywords,
    this.excludedKeywords,
    this.coverLetterInstructions,
    this.optimizeCv,
    this.sendFollowUp,
    this.followUpDays,
  });

  /// True when the patch carries real preferences, not just the on/off switch. The server
  /// treats such a save as completed setup.
  bool get hasPreferences => toJson().keys.any((k) => k != 'enabled');

  Map<String, dynamic> toJson() => {
        if (enabled != null) 'enabled': enabled,
        if (maxApplicationsPerDay != null) 'max_applications_per_day': maxApplicationsPerDay,
        if (matchStyle != null) 'min_match_percentage': matchStyle!.percentage,
        if (applyToRemoteOnly != null) 'apply_to_remote_only': applyToRemoteOnly,
        if (preferredJobTitles != null) 'preferred_job_titles': preferredJobTitles,
        if (preferredLocations != null) 'preferred_locations': preferredLocations,
        if (preferredIndustries != null) 'preferred_industries': preferredIndustries,
        if (excludedCompanies != null) 'excluded_companies': excludedCompanies,
        if (keywords != null) 'keywords': keywords,
        if (excludedKeywords != null) 'excluded_keywords': excludedKeywords,
        if (coverLetterInstructions != null) 'cover_letter_instructions': coverLetterInstructions,
        if (optimizeCv != null) 'optimize_cv': optimizeCv,
        if (sendFollowUp != null) 'send_follow_up': sendFollowUp,
        if (followUpDays != null) 'follow_up_days': followUpDays,
      };

  @override
  List<Object?> get props => [toJson()];
}

/// How many applications Auto-Apply has sent.
class AutoApplyStats extends Equatable {
  final int appliedToday;
  final int appliedLast7Days;
  final int appliedTotal;

  const AutoApplyStats({
    required this.appliedToday,
    required this.appliedLast7Days,
    required this.appliedTotal,
  });

  @override
  List<Object?> get props => [appliedToday, appliedLast7Days, appliedTotal];
}

/// A job Auto-Apply has applied to.
class AutoAppliedJob extends Equatable {
  final int jobId;
  final String slug;
  final String title;
  final String? company;
  final String? location;
  final num? matchPercentage;
  final DateTime? appliedAt;
  final int? applicationId;

  /// sent, under_review, shortlisted, interview_scheduled, interviewed, selected or rejected
  final String status;

  const AutoAppliedJob({
    required this.jobId,
    required this.slug,
    required this.title,
    this.company,
    this.location,
    this.matchPercentage,
    this.appliedAt,
    this.applicationId,
    required this.status,
  });

  @override
  List<Object?> get props => [jobId, slug, title, company, location, matchPercentage, appliedAt, applicationId, status];
}

/// Everything the Auto-Apply screen shows.
class AutoApplyStatus extends Equatable {
  final AutoApplyConfig config;

  /// False when the user's plan doesn't include Auto-Apply.
  final bool canAutoApply;

  /// False when the plan doesn't include tailoring the CV per job.
  final bool canOptimizeCv;

  /// True once the candidate has saved real preferences (the activation wizard has been done).
  final bool setupCompleted;
  final AutoApplyStats stats;
  final List<AutoAppliedJob> recent;

  const AutoApplyStatus({
    required this.config,
    required this.canAutoApply,
    required this.canOptimizeCv,
    required this.setupCompleted,
    required this.stats,
    required this.recent,
  });

  AutoApplyStatus copyWith({AutoApplyConfig? config, bool? setupCompleted}) => AutoApplyStatus(
        config: config ?? this.config,
        canAutoApply: canAutoApply,
        canOptimizeCv: canOptimizeCv,
        setupCompleted: setupCompleted ?? this.setupCompleted,
        stats: stats,
        recent: recent,
      );

  @override
  List<Object?> get props => [config, canAutoApply, canOptimizeCv, setupCompleted, stats, recent];
}
