import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/assessments_api.dart';
import '../domain/assessment.dart';

enum TakePhase { loading, intro, starting, taking, submitting, done, failed }

/// One person's answer to one question, as it stands on the phone.
class Answer {
  final int? optionId;
  final String text;
  const Answer({this.optionId, this.text = ''});

  bool get isEmpty => optionId == null && text.trim().isEmpty;
}

class TakeState {
  final TakePhase phase;
  final AssessmentInvite? invite;
  final AttemptPayload? attempt;
  final int index;
  final Map<int, Answer> answers;
  final AttemptResult? result;

  /// Something went wrong that the person can retry (starting, submitting or loading).
  final bool error;

  /// The server ended the test while the person was away.
  final bool leftTooOften;

  const TakeState({
    required this.phase,
    this.invite,
    this.attempt,
    this.index = 0,
    this.answers = const {},
    this.result,
    this.error = false,
    this.leftTooOften = false,
  });

  AssessmentQuestion? get question => attempt == null || attempt!.questions.isEmpty ? null : attempt!.questions[index];

  bool answered(AssessmentQuestion q) => !(answers[q.id]?.isEmpty ?? true);

  int get answeredCount => attempt == null ? 0 : attempt!.questions.where(answered).length;

  /// Required questions still without an answer (file questions cannot be answered here).
  int get missingRequired =>
      attempt == null ? 0 : attempt!.questions.where((q) => q.required && q.type != QuestionType.file && !answered(q)).length;

  TakeState copyWith({
    TakePhase? phase,
    AssessmentInvite? invite,
    AttemptPayload? attempt,
    int? index,
    Map<int, Answer>? answers,
    AttemptResult? result,
    bool? error,
    bool? leftTooOften,
  }) =>
      TakeState(
        phase: phase ?? this.phase,
        invite: invite ?? this.invite,
        attempt: attempt ?? this.attempt,
        index: index ?? this.index,
        answers: answers ?? this.answers,
        result: result ?? this.result,
        error: error ?? false,
        leftTooOften: leftTooOften ?? this.leftTooOften,
      );
}

/// Runs one timed assessment: shows the instructions, starts the clock, auto-saves answers, submits.
class AssessmentTakeCubit extends Cubit<TakeState> {
  final AssessmentsApi api;
  final String token;
  final DateTime Function() now;

  AssessmentTakeCubit(this.api, this.token, {DateTime Function()? now})
      : now = now ?? DateTime.now,
        super(const TakeState(phase: TakePhase.loading));

  DateTime? _deadline;

  /// Answers typed but not yet saved on the server.
  final Set<int> _unsaved = {};

  Future<void> load() async {
    emit(const TakeState(phase: TakePhase.loading));
    try {
      final invite = await api.details(token);
      emit(TakeState(phase: TakePhase.intro, invite: invite));
    } catch (_) {
      emit(const TakeState(phase: TakePhase.failed, error: true));
    }
  }

  /// Starts the test (the clock starts on the server), or carries on with one already started.
  Future<void> begin() async {
    final invite = state.invite;
    emit(state.copyWith(phase: TakePhase.starting));
    try {
      final attempt = await api.start(token);
      _deadline = now().add(Duration(seconds: attempt.secondsRemaining));
      final answers = {
        for (final q in attempt.questions)
          if (q.savedOption != null || (q.savedText ?? '').isNotEmpty) q.id: Answer(optionId: q.savedOption, text: q.savedText ?? ''),
      };
      emit(TakeState(phase: TakePhase.taking, invite: invite, attempt: attempt, answers: answers));
      checkTime();
    } catch (_) {
      emit(TakeState(phase: TakePhase.intro, invite: invite, error: true));
    }
  }

  /// Whole seconds left, rounded up so a 30 minute test starts at 30:00, not 29:59.
  int get secondsLeft =>
      _deadline == null ? 0 : ((_deadline!.difference(now()).inMilliseconds + 999) ~/ 1000).clamp(0, 1 << 30);

  /// Called every second: submits when the time is up.
  void checkTime() {
    if (state.phase == TakePhase.taking && _deadline != null && secondsLeft <= 0) {
      submit();
    }
  }

  void goTo(int index) {
    final attempt = state.attempt;
    if (attempt == null || index < 0 || index >= attempt.questions.length) return;
    flush();
    emit(state.copyWith(index: index));
  }

  /// A multiple-choice answer: saved straight away.
  Future<void> choose(int questionId, int optionId) async {
    if (state.phase != TakePhase.taking) return;
    emit(state.copyWith(answers: {...state.answers, questionId: Answer(optionId: optionId)}));
    await _save(questionId);
  }

  /// A written answer: kept on the phone and saved when the person moves on.
  void write(int questionId, String text) {
    if (state.phase != TakePhase.taking) return;
    emit(state.copyWith(answers: {...state.answers, questionId: Answer(text: text)}));
    _unsaved.add(questionId);
  }

  /// Saves written answers not yet saved. Failures stay queued for the next try.
  Future<void> flush() async {
    for (final id in _unsaved.toList()) {
      await _save(id);
    }
  }

  Future<void> _save(int questionId) async {
    final answer = state.answers[questionId];
    if (answer == null) return;
    try {
      final ended = await api.saveAnswer(token, questionId, optionId: answer.optionId, text: answer.optionId == null ? answer.text : null);
      _unsaved.remove(questionId);
      if (ended != null) emit(state.copyWith(phase: TakePhase.done, result: ended));
    } catch (_) {
      _unsaved.add(questionId);
    }
  }

  Future<void> submit() async {
    if (state.phase != TakePhase.taking && !(state.phase == TakePhase.submitting && state.error)) return;
    emit(state.copyWith(phase: TakePhase.submitting));
    await flush();
    if (state.phase == TakePhase.done) return;
    try {
      final result = await api.submit(token);
      emit(state.copyWith(phase: TakePhase.done, result: result));
    } catch (_) {
      emit(state.copyWith(phase: TakePhase.submitting, error: true));
    }
  }

  /// The app was left during the test. The server counts these and ends the test after too many.
  Future<void> reportLeaving() async {
    if (state.phase != TakePhase.taking) return;
    try {
      final ended = await api.reportLeaving(token);
      if (ended) {
        emit(state.copyWith(phase: TakePhase.done, result: const AttemptResult(endedByServer: true), leftTooOften: true));
      }
    } catch (_) {
      // A missed report only helps the person; nothing to do.
    }
  }
}
