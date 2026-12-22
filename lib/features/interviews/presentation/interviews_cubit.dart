import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/interviews_api.dart';
import '../domain/interview.dart';

sealed class InterviewsState {
  const InterviewsState();
}

class InterviewsLoading extends InterviewsState {
  const InterviewsLoading();
}

class InterviewsFailed extends InterviewsState {
  final String message;
  const InterviewsFailed(this.message);
}

class InterviewsLoaded extends InterviewsState {
  final List<Interview> interviews;

  /// Applications whose attendance is being confirmed right now.
  final Set<int> confirming;

  /// Why confirming failed, by application, so the card can show it.
  final Map<int, String> confirmErrors;

  const InterviewsLoaded(this.interviews,
      {this.confirming = const {}, this.confirmErrors = const {}});

  InterviewGroups get groups => InterviewGroups.of(interviews);

  InterviewsLoaded copyWith(
          {List<Interview>? interviews,
          Set<int>? confirming,
          Map<int, String>? confirmErrors}) =>
      InterviewsLoaded(interviews ?? this.interviews,
          confirming: confirming ?? this.confirming,
          confirmErrors: confirmErrors ?? this.confirmErrors);
}

class InterviewsCubit extends Cubit<InterviewsState> {
  final InterviewsApi api;

  InterviewsCubit(this.api) : super(const InterviewsLoading());

  Future<void> load() async {
    if (state is! InterviewsLoaded) emit(const InterviewsLoading());
    try {
      emit(InterviewsLoaded(await api.load()));
    } catch (e) {
      if (state is! InterviewsLoaded) emit(InterviewsFailed(_message(e)));
    }
  }

  /// "Confirm I'll attend": the server confirms and emails the employer.
  Future<void> confirm(Interview interview) async {
    final current = state;
    if (current is! InterviewsLoaded ||
        current.confirming.contains(interview.applicationId)) return;

    emit(current.copyWith(
      confirming: {...current.confirming, interview.applicationId},
      confirmErrors: {...current.confirmErrors}
        ..remove(interview.applicationId),
    ));
    try {
      await api.confirm(interview.applicationId);
      final now = DateTime.now();
      _update(
        interview.applicationId,
        (i) => i.copyWith(confirmedAt: now),
        done: (s) => s.copyWith(
            confirming: {...s.confirming}..remove(interview.applicationId)),
      );
    } catch (e) {
      final latest = state;
      if (latest is InterviewsLoaded) {
        emit(latest.copyWith(
          confirming: {...latest.confirming}..remove(interview.applicationId),
          confirmErrors: {
            ...latest.confirmErrors,
            interview.applicationId: _message(e)
          },
        ));
      }
    }
  }

  /// Keeps freshly made tips on the card so reopening them is instant.
  void rememberPrep(Interview interview, InterviewPrep prep) {
    _update(interview.applicationId, (i) => i.copyWith(prep: prep),
        onlyId: interview.id);
  }

  void _update(int applicationId, Interview Function(Interview) change,
      {InterviewsLoaded Function(InterviewsLoaded)? done, String? onlyId}) {
    final current = state;
    if (current is! InterviewsLoaded) return;
    var next = current.copyWith(
      interviews: [
        for (final i in current.interviews)
          (i.applicationId == applicationId &&
                  (onlyId == null || i.id == onlyId))
              ? change(i)
              : i,
      ],
    );
    if (done != null) next = done(next);
    emit(next);
  }

  static String _message(Object e) {
    final text =
        e.toString().replaceFirst(RegExp(r'^\w*Exception:\s*'), '').trim();
    return text.isEmpty ? 'Something went wrong' : text;
  }
}
