import 'package:equatable/equatable.dart';

import '../../domain/entities/jobs_response.dart';
import 'job_listing_model.dart';

/// Jobs response model for the jobs list
class JobsResponseModel extends Equatable {
  /// List of jobs
  final List<JobListingModel> jobs;

  /// List of sponsored jobs
  final List<JobListingModel> sponsoredJobs;

  /// Current page
  final int page;

  /// Number of jobs per page
  final int perPage;

  /// Total number of jobs
  final int total;

  /// Whether there are more jobs to load
  final bool hasMore;

  /// Constructor
  const JobsResponseModel({
    required this.jobs,
    required this.sponsoredJobs,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  /// Parse one list, dropping any single listing that cannot be read rather than failing all.
  static List<JobListingModel> _parseJobs(dynamic list) {
    if (list is! List) return const [];
    final jobs = <JobListingModel>[];
    for (final item in list) {
      try {
        jobs.add(JobListingModel.fromJson(Map<String, dynamic>.from(item as Map)));
      } catch (_) {
        // Skip it: one malformed listing must not blank the whole screen.
      }
    }
    return jobs;
  }

  /// Create a jobs response model from JSON
  factory JobsResponseModel.fromJson(Map<String, dynamic> json) {
    final meta = (json['meta'] as Map?) ?? const {};
    int number(String key, int fallback) => (meta[key] as num?)?.toInt() ?? fallback;

    return JobsResponseModel(
      jobs: _parseJobs(json['data']),
      sponsoredJobs: _parseJobs(json['sponsored_jobs']),
      page: number('page', 1),
      perPage: number('per_page', 0),
      total: number('total', 0),
      hasMore: meta['has_more'] == true,
    );
  }

  /// Convert model to entity
  JobsResponse toEntity() {
    return JobsResponse(
      jobs: jobs.map((job) => job.toEntity()).toList(),
      sponsoredJobs: sponsoredJobs.map((job) => job.toEntity()).toList(),
      page: page,
      perPage: perPage,
      total: total,
      hasMore: hasMore,
    );
  }

  @override
  List<Object?> get props => [
        jobs,
        sponsoredJobs,
        page,
        perPage,
        total,
        hasMore,
      ];
}