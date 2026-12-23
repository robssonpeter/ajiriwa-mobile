import 'package:equatable/equatable.dart';

/// Where an interview's details came from.
enum InterviewSource {
  /// The employer scheduled it on Ajiriwa: date and place are confirmed.
  scheduled,

  /// A date was read out of the employer's email reply; the venue or link is not confirmed here.
  emailDetected,

  /// The employer has invited the candidate but no date is known yet.
  pendingDetails;

  static InterviewSource parse(Object? value) => switch (value) {
        'scheduled' => InterviewSource.scheduled,
        'email_detected' => InterviewSource.emailDetected,
        _ => InterviewSource.pendingDetails,
      };
}

/// What to do to get ready: tips, questions the interviewer may ask, and good questions to ask.
class InterviewPrep extends Equatable {
  final List<String> tips;
  final List<String> likelyQuestions;
  final List<String> questionsToAsk;

  const InterviewPrep(
      {this.tips = const [],
      this.likelyQuestions = const [],
      this.questionsToAsk = const []});

  bool get isEmpty =>
      tips.isEmpty && likelyQuestions.isEmpty && questionsToAsk.isEmpty;

  factory InterviewPrep.fromJson(Object? json) {
    List<String> lines(Object? value) => value is List
        ? [
            for (final item in value)
              if (item is String && item.trim().isNotEmpty) item.trim()
          ]
        : const [];

    if (json is! Map) return const InterviewPrep();
    return InterviewPrep(
      tips: lines(json['tips']),
      likelyQuestions: lines(json['likely_questions']),
      questionsToAsk: lines(json['questions_to_ask']),
    );
  }

  @override
  List<Object?> get props => [tips, likelyQuestions, questionsToAsk];
}

/// One interview the candidate has been invited to.
class Interview extends Equatable {
  /// A number for interviews scheduled on Ajiriwa, `app-12` for ones that were not.
  final String id;
  final InterviewSource source;
  final DateTime? startsAt;
  final bool hasTime;
  final String formattedDate;

  /// 1 face to face, 2 telephone, 3 virtual.
  final int? type;
  final String typeLabel;
  final String? venue;
  final String? meetingLink;
  final String? notes;
  final bool done;
  final String jobTitle;
  final String companyName;
  final String? companyLogo;
  final int applicationId;
  final String? jobSlug;
  final DateTime? confirmedAt;

  /// When the candidate told the employer they cannot attend, if they did.
  final DateTime? declinedAt;
  final bool selfReported;
  final InterviewPrep? prep;

  const Interview({
    required this.id,
    required this.source,
    required this.startsAt,
    required this.hasTime,
    required this.formattedDate,
    required this.type,
    required this.typeLabel,
    required this.venue,
    required this.meetingLink,
    required this.notes,
    required this.done,
    required this.jobTitle,
    required this.companyName,
    required this.companyLogo,
    required this.applicationId,
    required this.jobSlug,
    required this.confirmedAt,
    this.declinedAt,
    required this.selfReported,
    required this.prep,
  });

  bool get confirmed => confirmedAt != null;
  bool get declined => declinedAt != null;

  /// Preparation tips can be generated for interviews scheduled on Ajiriwa.
  bool get canPrepare =>
      source == InterviewSource.scheduled && int.tryParse(id) != null;

  /// Confirming and declining undo each other, as they do on the server.
  Interview copyWith({
    DateTime? confirmedAt,
    DateTime? declinedAt,
    bool clearConfirmed = false,
    bool clearDeclined = false,
    InterviewPrep? prep,
  }) =>
      Interview(
        id: id,
        source: source,
        startsAt: startsAt,
        hasTime: hasTime,
        formattedDate: formattedDate,
        type: type,
        typeLabel: typeLabel,
        venue: venue,
        meetingLink: meetingLink,
        notes: notes,
        done: done,
        jobTitle: jobTitle,
        companyName: companyName,
        companyLogo: companyLogo,
        applicationId: applicationId,
        jobSlug: jobSlug,
        confirmedAt: clearConfirmed ? null : (confirmedAt ?? this.confirmedAt),
        declinedAt: clearDeclined ? null : (declinedAt ?? this.declinedAt),
        selfReported: selfReported,
        prep: prep ?? this.prep,
      );

  factory Interview.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key]?.toString().trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    final date = text('date');
    final time = text('time');
    DateTime? startsAt;
    if (date != null) {
      // "2026-12-24" (maybe with a time already), plus "10:30" or "10:30:00".
      final day = DateTime.tryParse(
          date.substring(0, date.length < 10 ? date.length : 10));
      if (day != null) {
        final parts = (time ?? '').split(':');
        final hour = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0;
        final minute = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
        startsAt = DateTime(day.year, day.month, day.day, hour, minute);
      }
    }

    final prepJson = json['prep_tips'];
    final prep = prepJson is Map ? InterviewPrep.fromJson(prepJson) : null;

    return Interview(
      id: json['id'].toString(),
      source: InterviewSource.parse(json['source']),
      startsAt: startsAt,
      hasTime: time != null,
      formattedDate: text('formatted_date') ?? '',
      type: (json['interview_type'] as num?)?.toInt(),
      typeLabel: text('type_label') ?? 'Interview',
      venue: text('venue'),
      meetingLink: text('meeting_link'),
      notes: text('notes'),
      done: json['done'] == true || json['done'] == 1,
      jobTitle: text('job_title') ?? '',
      companyName: text('company_name') ?? '',
      companyLogo: text('company_logo'),
      applicationId: (json['application_id'] as num?)?.toInt() ?? 0,
      jobSlug: text('job_slug'),
      confirmedAt: DateTime.tryParse(text('interview_confirmed_at') ?? ''),
      declinedAt: DateTime.tryParse(text('interview_declined_at') ?? ''),
      selfReported: json['self_reported'] == true,
      prep: prep == null || prep.isEmpty ? null : prep,
    );
  }

  @override
  List<Object?> get props => [id, source, startsAt, confirmedAt, declinedAt, prep, done];
}

/// The interviews in the groups the screen shows them in.
class InterviewGroups {
  /// Coming up, soonest first (an interview stays here until a couple of hours after it starts).
  final List<Interview> upcoming;

  /// Invited, but no date yet.
  final List<Interview> awaitingDetails;

  /// Done or over, most recent first.
  final List<Interview> past;

  const InterviewGroups(
      {required this.upcoming,
      required this.awaitingDetails,
      required this.past});

  bool get isEmpty =>
      upcoming.isEmpty && awaitingDetails.isEmpty && past.isEmpty;

  factory InterviewGroups.of(Iterable<Interview> interviews, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final cutoff = current.subtract(const Duration(hours: 2));

    final upcoming = <Interview>[];
    final awaiting = <Interview>[];
    final past = <Interview>[];

    for (final interview in interviews) {
      final starts = interview.startsAt;
      if (starts == null) {
        // No date: still waiting for details, unless it is already marked done.
        (interview.done ? past : awaiting).add(interview);
      } else if (interview.done || starts.isBefore(cutoff)) {
        past.add(interview);
      } else {
        upcoming.add(interview);
      }
    }

    upcoming.sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
    past.sort((a, b) =>
        (b.startsAt ?? DateTime(0)).compareTo(a.startsAt ?? DateTime(0)));
    return InterviewGroups(
        upcoming: upcoming, awaitingDetails: awaiting, past: past);
  }
}

/// Whole days from today to the interview's day: 0 today, 1 tomorrow.
int daysUntil(DateTime startsAt, {DateTime? now}) {
  final today = now ?? DateTime.now();
  return DateTime(startsAt.year, startsAt.month, startsAt.day)
      .difference(DateTime(today.year, today.month, today.day))
      .inDays;
}
