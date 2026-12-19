import 'package:equatable/equatable.dart';

/// The candidate's Auto-Apply preferences.
class AutoApplyConfig extends Equatable {
  final bool enabled;
  final int maxApplicationsPerDay;
  final int minMatchPercentage;
  final bool applyToRemoteOnly;
  final List<String> preferredJobTitles;
  final List<String> preferredLocations;

  const AutoApplyConfig({
    required this.enabled,
    required this.maxApplicationsPerDay,
    required this.minMatchPercentage,
    required this.applyToRemoteOnly,
    required this.preferredJobTitles,
    required this.preferredLocations,
  });

  @override
  List<Object?> get props => [
        enabled,
        maxApplicationsPerDay,
        minMatchPercentage,
        applyToRemoteOnly,
        preferredJobTitles,
        preferredLocations,
      ];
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
  final AutoApplyStats stats;
  final List<AutoAppliedJob> recent;

  const AutoApplyStatus({
    required this.config,
    required this.canAutoApply,
    required this.stats,
    required this.recent,
  });

  AutoApplyStatus copyWith({AutoApplyConfig? config}) => AutoApplyStatus(
        config: config ?? this.config,
        canAutoApply: canAutoApply,
        stats: stats,
        recent: recent,
      );

  @override
  List<Object?> get props => [config, canAutoApply, stats, recent];
}
