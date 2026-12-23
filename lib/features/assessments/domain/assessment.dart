import 'package:equatable/equatable.dart';

enum AssessmentStatus {
  pending,
  inProgress,
  completed,
  expired,
  voided;

  static AssessmentStatus parse(Object? value) => switch (value) {
        'in_progress' => AssessmentStatus.inProgress,
        'completed' => AssessmentStatus.completed,
        'expired' => AssessmentStatus.expired,
        'voided' => AssessmentStatus.voided,
        _ => AssessmentStatus.pending,
      };
}

/// An assessment an employer invited the candidate to.
class AssessmentInvite extends Equatable {
  final String token;
  final AssessmentStatus status;
  final String title;
  final String jobTitle;
  final String companyName;
  final String? companyLogo;
  final int applicationId;
  final int timeLimitMinutes;
  final int questionCount;
  final int? passScore;
  final DateTime? expiresAt;
  final int? secondsRemaining;
  final DateTime? completedAt;
  final int? scorePercent;
  final bool? passed;
  final String? instructions;

  /// Written answers still waiting for the employer: no percentage yet, only the multiple-choice result.
  final bool pendingReview;
  final int mcqCorrect;
  final int mcqTotal;

  const AssessmentInvite({
    required this.token,
    required this.status,
    required this.title,
    required this.jobTitle,
    required this.companyName,
    required this.companyLogo,
    required this.applicationId,
    required this.timeLimitMinutes,
    required this.questionCount,
    required this.passScore,
    required this.expiresAt,
    required this.secondsRemaining,
    required this.completedAt,
    required this.scorePercent,
    required this.passed,
    required this.instructions,
    this.pendingReview = false,
    this.mcqCorrect = 0,
    this.mcqTotal = 0,
  });

  /// Can be started now (or carried on with): invited and not past its deadline.
  bool canTake({DateTime? now}) {
    if (status == AssessmentStatus.inProgress) return true;
    if (status != AssessmentStatus.pending) return false;
    final deadline = expiresAt;
    return deadline == null || deadline.isAfter(now ?? DateTime.now());
  }

  factory AssessmentInvite.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key]?.toString().trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    int? whole(String key) => (json[key] is num) ? (json[key] as num).toInt() : int.tryParse('${json[key] ?? ''}');

    return AssessmentInvite(
      token: json['token'].toString(),
      status: AssessmentStatus.parse(json['status']),
      title: text('title') ?? '',
      jobTitle: text('job_title') ?? '',
      companyName: text('company_name') ?? '',
      companyLogo: text('company_logo'),
      applicationId: whole('application_id') ?? 0,
      timeLimitMinutes: whole('time_limit_minutes') ?? 0,
      questionCount: whole('question_count') ?? 0,
      passScore: whole('pass_score'),
      expiresAt: DateTime.tryParse(text('expires_at') ?? ''),
      secondsRemaining: whole('seconds_remaining'),
      completedAt: DateTime.tryParse(text('completed_at') ?? ''),
      scorePercent: whole('score_percent'),
      passed: json['passed'] is bool ? json['passed'] as bool : null,
      instructions: text('instructions'),
      pendingReview: json['pending_review'] == true,
      mcqCorrect: whole('mcq_correct') ?? 0,
      mcqTotal: whole('mcq_total') ?? 0,
    );
  }

  @override
  List<Object?> get props => [token, status, secondsRemaining, scorePercent, passed, pendingReview];
}

class AssessmentOption extends Equatable {
  final int id;
  final String text;
  const AssessmentOption(this.id, this.text);

  @override
  List<Object?> get props => [id, text];
}

enum QuestionType {
  multipleChoice,
  shortAnswer,

  /// File upload: the website cannot take these yet either.
  file;

  static QuestionType parse(Object? value) => switch (value) {
        'mcq' => QuestionType.multipleChoice,
        'file' => QuestionType.file,
        _ => QuestionType.shortAnswer,
      };
}

class AssessmentQuestion extends Equatable {
  final int id;
  final String text;
  final QuestionType type;
  final int points;
  final bool required;
  final List<AssessmentOption> options;
  final int? savedOption;
  final String? savedText;

  const AssessmentQuestion({
    required this.id,
    required this.text,
    required this.type,
    required this.points,
    required this.required,
    required this.options,
    required this.savedOption,
    required this.savedText,
  });

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) => AssessmentQuestion(
        id: (json['id'] as num).toInt(),
        text: '${json['question_text'] ?? ''}'.trim(),
        type: QuestionType.parse(json['type']),
        points: (json['points'] as num?)?.toInt() ?? 0,
        required: json['is_required'] == true || json['is_required'] == 1,
        options: [
          for (final o in (json['options'] as List?) ?? const [])
            if (o is Map) AssessmentOption((o['id'] as num).toInt(), '${o['option_text'] ?? ''}'.trim()),
        ],
        savedOption: (json['saved_option'] as num?)?.toInt(),
        savedText: json['saved_text']?.toString(),
      );

  @override
  List<Object?> get props => [id, text, type, options];
}

/// A test that has been started: its questions and how long is left.
class AttemptPayload {
  final String token;
  final String title;
  final int secondsRemaining;
  final List<AssessmentQuestion> questions;

  const AttemptPayload({required this.token, required this.title, required this.secondsRemaining, required this.questions});

  factory AttemptPayload.fromJson(Map<String, dynamic> json) => AttemptPayload(
        token: json['token'].toString(),
        title: '${(json['assessment'] as Map?)?['title'] ?? ''}',
        secondsRemaining: (json['seconds_remaining'] as num?)?.toInt() ?? 0,
        questions: [
          for (final q in (json['questions'] as List?) ?? const [])
            if (q is Map) AssessmentQuestion.fromJson(Map<String, dynamic>.from(q)),
        ],
      );
}

/// What came back from submitting.
class AttemptResult extends Equatable {
  final int? scorePercent;
  final bool? passed;

  /// Written answers wait for the employer: no percentage yet, only the multiple-choice result.
  final bool pendingReview;
  final int mcqCorrect;
  final int mcqTotal;

  /// The server ended it (time ran out, or too many times away from the test).
  final bool endedByServer;

  const AttemptResult({
    this.scorePercent,
    this.passed,
    this.pendingReview = false,
    this.mcqCorrect = 0,
    this.mcqTotal = 0,
    this.endedByServer = false,
  });

  factory AttemptResult.fromJson(Map<String, dynamic> json) => AttemptResult(
        scorePercent: (json['score_percent'] as num?)?.toInt(),
        passed: json['passed'] is bool ? json['passed'] as bool : null,
        pendingReview: json['pending_review'] == true,
        mcqCorrect: (json['mcq_correct'] as num?)?.toInt() ?? 0,
        mcqTotal: (json['mcq_total'] as num?)?.toInt() ?? 0,
        endedByServer: json['timeout'] == true || json['auto_submitted'] == true,
      );

  @override
  List<Object?> get props => [scorePercent, passed, pendingReview, mcqCorrect, mcqTotal, endedByServer];
}

/// "12:05" or "1:02:09": time left, for the clock.
String formatClock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}
