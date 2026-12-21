import 'package:equatable/equatable.dart';

import '../../domain/entities/job_listing.dart';

/// Job listing model for the jobs list
class JobListingModel extends Equatable {
  /// Job ID
  final int id;

  /// Job slug for URL
  final String slug;

  /// Job title
  final String title;

  /// Company name
  final String? companyName;

  /// Job location
  final String location;

  /// Job type (e.g., Full-Time)
  final String jobType;

  /// Posted time ago text (e.g., "2 days ago")
  final String postedTimeago;

  /// Company logo URL
  final String? companyLogoUrl;

  /// Whether the user has applied for this job
  final bool isApplied;

  /// Whether the user has saved this job
  final bool isSaved;

  /// Closing date (`YYYY-MM-DD`), when the server sends it
  final String? deadline;

  /// Constructor
  const JobListingModel({
    required this.id,
    required this.slug,
    required this.title,
    this.companyName,
    required this.location,
    required this.jobType,
    required this.postedTimeago,
    this.companyLogoUrl,
    required this.isApplied,
    required this.isSaved,
    this.deadline,
  });

  /// Create a job listing model from JSON.
  ///
  /// Listings come from many employers and several fields are legitimately empty (a remote role
  /// with no location, for example), so missing values become empty strings instead of
  /// throwing and taking the whole list down with them.
  factory JobListingModel.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString().trim() ?? '';

    return JobListingModel(
      id: (json['id'] as num).toInt(),
      slug: text('slug'),
      title: text('title').isEmpty ? 'Untitled job' : text('title'),
      companyName: json['company_name']?.toString(),
      location: text('location'),
      jobType: text('job_type'),
      postedTimeago: text('posted_timeago'),
      companyLogoUrl: json['company_logo_url']?.toString(),
      isApplied: json['is_applied'] == true || json['is_applied'] == 1,
      isSaved: json['is_saved'] == true || json['is_saved'] == 1,
      deadline: json['deadline']?.toString(),
    );
  }

  /// Convert model to entity
  JobListing toEntity() {
    return JobListing(
      id: id,
      slug: slug,
      title: title,
      companyName: companyName,
      location: location,
      jobType: jobType,
      postedTimeago: postedTimeago,
      companyLogoUrl: companyLogoUrl,
      isApplied: isApplied,
      isSaved: isSaved,
      deadline: deadline,
    );
  }

  @override
  List<Object?> get props => [
        id,
        slug,
        title,
        companyName,
        location,
        jobType,
        postedTimeago,
        companyLogoUrl,
        isApplied,
        isSaved,
        deadline,
      ];
}
