import 'package:equatable/equatable.dart';

/// Application entity representing a job application
class Application extends Equatable {
  /// Job title
  final String jobTitle;
  
  /// Job ID
  final int jobId;
  
  /// Date when the application was submitted
  final String appliedOn;
  
  /// Status of the application
  final String applicationStatus;
  
  /// Current status of the application
  final String currentStatus;
  
  /// Time ago in human readable format
  final String timeAgo;
  
  /// Company name
  final String companyName;

  final int applicationId;

  /// The job's closing date (`YYYY-MM-DD`), when the server sends it.
  final String? deadline;

  /// The job's slug, used to continue a draft.
  final String? jobSlug;

  /// Whether the job still accepts applications; null when the server does not say.
  final bool? jobOpen;

  /// Sent by Auto-Apply rather than by the user.
  final bool autoApplied;

  /// The company's logo, when it has one.
  final String? companyLogoUrl;

  /// A saved draft rather than a submitted application.
  bool get isDraft => applicationStatus == 'Drafted';

  /// Constructor
  const Application({
    required this.jobTitle,
    required this.jobId,
    required this.appliedOn,
    required this.applicationStatus,
    required this.currentStatus,
    required this.timeAgo,
    required this.companyName,
    required this.applicationId,
    this.deadline,
    this.jobSlug,
    this.jobOpen,
    this.autoApplied = false,
    this.companyLogoUrl,
  });

  @override
  List<Object?> get props => [
    jobTitle,
    jobId,
    appliedOn,
    applicationStatus,
    currentStatus,
    timeAgo,
    companyName,
    applicationId,
    deadline,
    jobSlug,
    jobOpen,
    autoApplied,
    companyLogoUrl,
  ];
}