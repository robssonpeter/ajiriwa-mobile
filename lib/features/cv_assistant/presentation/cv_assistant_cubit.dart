import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/cv_assistant_api.dart';
import '../domain/cv_draft.dart';

enum CvAssistantPhase { filling, writing, questions, ready, saving, saved }

class CvAssistantState {
  final CvAssistantPhase phase;
  final CvBuildResult? result;

  /// Set when the last step failed; the phase says which screen to stay on.
  final String? error;

  /// Only once saved: whether the CV is a draft until a plan is bought.
  final bool isDraft;

  const CvAssistantState(this.phase,
      {this.result, this.error, this.isDraft = false});
}

/// Runs the CV writer: write, ask up to a few questions, write again, then save to the profile.
class CvAssistantCubit extends Cubit<CvAssistantState> {
  final CvAssistantApi api;
  final int candidateId;

  /// Questions are asked at most twice, as on the website.
  static const maxRounds = 2;

  CvAssistantCubit(this.api, this.candidateId)
      : super(const CvAssistantState(CvAssistantPhase.filling));

  /// Everything the person has told us so far, kept for the next round.
  CvDraft? _draft;
  final Map<String, String> _answers = {};

  Future<void> write(CvDraft draft) async {
    _draft = draft;
    _answers.clear();
    await _build(round: 0);
  }

  /// Sends the answers to the questions and writes again; skipping stops further questions.
  Future<void> answer(Map<String, String> answers, {bool skip = false}) async {
    final result = state.result;
    if (_draft == null || result == null) return;

    _answers.addAll({
      for (final e in answers.entries)
        if (e.value.trim().isNotEmpty) e.key: e.value.trim()
    });
    await _build(round: result.round + 1, stop: skip);
  }

  Future<void> _build({required int round, bool stop = false}) async {
    final previous = state.result;
    emit(CvAssistantState(CvAssistantPhase.writing, result: previous));
    try {
      final result = await api.build(candidateId, _draft!,
          answers: _answers, round: round, stopQuestions: stop);

      if (result.cv.data.isEmpty) throw Exception('empty');

      final asksAgain =
          result.questions.isNotEmpty && !stop && round < maxRounds;
      emit(CvAssistantState(
          asksAgain ? CvAssistantPhase.questions : CvAssistantPhase.ready,
          result: _withRound(result, round)));
    } catch (e) {
      emit(CvAssistantState(
        previous == null
            ? CvAssistantPhase.filling
            : CvAssistantPhase.questions,
        result: previous,
        error: _message(e),
      ));
    }
  }

  CvBuildResult _withRound(CvBuildResult result, int round) =>
      CvBuildResult(cv: result.cv, questions: result.questions, round: round);

  Future<void> save() async {
    final result = state.result;
    if (result == null) return;

    emit(CvAssistantState(CvAssistantPhase.saving, result: result));
    try {
      final saved = await api.save(candidateId, result.cv);
      emit(CvAssistantState(CvAssistantPhase.saved,
          result: result, isDraft: saved.isDraft));
    } catch (e) {
      emit(CvAssistantState(CvAssistantPhase.ready,
          result: result, error: _message(e)));
    }
  }

  /// Goes back to the form, keeping what was typed.
  void startOver() => emit(const CvAssistantState(CvAssistantPhase.filling));

  /// Something to say went wrong; the screen words it in the app's language.
  static String _message(Object e) => e.toString();
}
