import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class PreApplyAnalysis extends Equatable {
  final int? id;
  final int score;
  final String screeningSummary;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;
  final int rankingScore;
  final String shortlistLikelihood;
  final String shortlistReasoning;
  final List<String> improvementTips;
  final List<String> pros;
  final List<String> cons;
  final String recommendation;
  final int? draftId;

  /// Ready-made fixes (the text already written from the candidate's CV), most useful first.
  final List<AnalysisFix> fixes;

  /// Requirements the candidate does not meet, each with an honest cover-letter sentence.
  final List<AnalysisGap> cantFix;

  /// The score before the latest re-check, to show the change.
  final int? previousScore;

  /// A free preview: only some fixes can be used until the analysis is unlocked.
  final bool locked;

  /// When this analysis was made (shown so a stored one is not mistaken for a fresh check).
  final DateTime? analyzedAt;

  /// Free re-checks left for this job (null when not known); none counted on a plan.
  final int? freeRechecksLeft;
  final bool unlimitedRechecks;

  const PreApplyAnalysis({
    this.id,
    required this.score,
    required this.screeningSummary,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.rankingScore,
    required this.shortlistLikelihood,
    required this.shortlistReasoning,
    required this.improvementTips,
    required this.pros,
    required this.cons,
    required this.recommendation,
    this.draftId,
    this.fixes = const [],
    this.cantFix = const [],
    this.previousScore,
    this.locked = false,
    this.analyzedAt,
    this.freeRechecksLeft,
    this.unlimitedRechecks = false,
  });

  Color get scoreColor {
    if (score >= 75) return const Color(0xFF10B981); // green
    if (score >= 50) return const Color(0xFFF59E0B); // amber
    return const Color(0xFFEF4444); // red
  }

  /// The same tones, darkened to be readable as text on white.
  Color get scoreTextColor {
    if (score >= 75) return const Color(0xFF047857);
    if (score >= 50) return const Color(0xFFB45309);
    return const Color(0xFFB91C1C);
  }

  @override
  List<Object?> get props => [
        id, score, screeningSummary, matchedKeywords, missingKeywords,
        rankingScore, shortlistLikelihood, shortlistReasoning,
        improvementTips, pros, cons, recommendation, draftId,
      ];
}


/// One suggested change, with its text ready to use.
class AnalysisFix extends Equatable {
  final String id;

  /// cv_experience, cv_summary, cover_letter or screening
  final String target;
  final String title;
  final String why;

  /// replace or add
  final String action;
  final String before;
  final String after;
  final int? screeningId;
  final bool applied;

  /// The text that went into the application when the fix was used (it may differ from [after]:
  /// edited, or written with Ari). Null when not applied, or stored before the server kept it.
  final String? appliedText;
  final bool locked;

  /// The AI's estimate of the points this fix adds to the score, when it gave one.
  final int? impact;

  const AnalysisFix({
    required this.id,
    required this.target,
    required this.title,
    required this.why,
    required this.action,
    required this.before,
    required this.after,
    this.screeningId,
    this.applied = false,
    this.appliedText,
    this.locked = false,
    this.impact,
  });

  /// What to show for this fix: the text used once applied, the suggestion before.
  String get shownText => applied && (appliedText ?? '').trim().isNotEmpty ? appliedText!.trim() : after;

  bool get isCv => target == 'cv_experience' || target == 'cv_summary';
  bool get isCoverLetter => target == 'cover_letter';
  bool get isScreening => target == 'screening';

  @override
  List<Object?> get props => [id, applied, appliedText, after];
}

/// A requirement the candidate does not meet, and how to address it honestly.
class AnalysisGap extends Equatable {
  final String gap;
  final String howToHandle;

  const AnalysisGap({required this.gap, required this.howToHandle});

  @override
  List<Object?> get props => [gap, howToHandle];
}
