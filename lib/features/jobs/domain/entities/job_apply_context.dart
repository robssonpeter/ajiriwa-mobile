import 'package:equatable/equatable.dart';

import 'job_details.dart';

/// Job apply context entity
class JobApplyContext extends Equatable {
  /// Job details
  final JobDetails job;

  /// Candidate information
  final Candidate candidate;

  /// Certificates
  final List<Certificate> certificates;

  /// Whether the user has already applied for this job
  final bool applied;

  /// Application information (if already applied)
  final JobApplication? application;

  /// Remembered application information (if any)
  final Map<String, dynamic>? remembered;

  /// Whether an application has actually been submitted. A saved draft does not count, so the
  /// apply form stays open for it (servers that predate the draft fix still report it as applied).
  bool get hasSubmitted => applied && !(application?.isDraft ?? false);

  /// Constructor
  const JobApplyContext({
    required this.job,
    required this.candidate,
    required this.certificates,
    required this.applied,
    this.application,
    this.remembered,
  });

  @override
  List<Object?> get props => [
        job,
        candidate,
        certificates,
        applied,
        application,
        remembered,
      ];
}

/// Candidate entity
class Candidate extends Equatable {
  /// Candidate ID
  final int id;

  /// First name
  final String firstName;

  /// Last name
  final String lastName;

  /// Professional title
  final String? professionalTitle;

  /// Profile completion percentage
  final int profileCompletion;

  /// Constructor
  const Candidate({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.professionalTitle,
    required this.profileCompletion,
  });

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        professionalTitle,
        profileCompletion,
      ];
}

/// Certificate entity
class Certificate extends Equatable {
  /// Certificate label (name)
  final String label;

  /// Certificate code (ID)
  final int code;

  /// Constructor
  const Certificate({
    required this.label,
    required this.code,
  });

  @override
  List<Object?> get props => [label, code];
}

/// Job application entity
class JobApplication extends Equatable {
  /// Application ID
  final int id;

  /// Application status
  final String status;

  /// Application date
  final String appliedAt;

  /// The status in words (the API sends the number).
  String get statusLabel {
    const labels = {
      '0': 'Drafted',
      '1': 'Applied',
      '2': 'Rejected',
      '3': 'Shortlisted',
      '4': 'To be interviewed',
      '5': 'Interviewed',
      '6': 'Selected',
    };
    return labels[status.trim()] ?? status;
  }

  /// A saved draft: work in progress, not a submitted application.
  bool get isDraft {
    final value = status.trim().toLowerCase();
    return value == '0' || value == 'draft' || value == 'drafted';
  }

  /// Constructor
  const JobApplication({
    required this.id,
    required this.status,
    required this.appliedAt,
  });

  @override
  List<Object?> get props => [id, status, appliedAt];
}