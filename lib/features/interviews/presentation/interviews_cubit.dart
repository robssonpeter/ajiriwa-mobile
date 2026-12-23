import '../domain/interview_invite.dart';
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

  /// Applications whose "I can't attend" is being sent right now.
  final Set<int> declining;

  /// Why confirming failed, by application, so the card can show it.
  final Map<int, String> confirmErrors;

  /// Interview times an employer offered, waiting for a choice.
  final List<InterviewInvite> invites;

  /// The invite being booked right now.
  final String? booking;

  /// Why booking an invite failed, by invite token.
  final Map<String, String> bookErrors;

  const InterviewsLoaded(this.interviews,
      {this.confirming = const {},
      this.declining = const {},
      this.confirmErrors = const {},
      this.invites = const [],
      this.booking,
      this.bookErrors = const {}});

  InterviewGroups get groups => InterviewGroups.of(interviews);

  InterviewsLoaded copyWith({
    List<Interview>? interviews,
    Set<int>? confirming,
    Set<int>? declining,
    Map<int, String>? confirmErrors,
    List<InterviewInvite>? invites,
    String? booking,
    bool clearBooking = false,
    Map<String, String>? bookErrors,
  }) =>
      InterviewsLoaded(interviews ?? this.interviews,
          confirming: confirming ?? this.confirming,
          declining: declining ?? this.declining,
          confirmErrors: confirmErrors ?? this.confirmErrors,
          invites: invites ?? this.invites,
          booking: clearBooking ? null : (booking ?? this.booking),
          bookErrors: bookErrors ?? this.bookErrors);
}

class InterviewsCubit extends Cubit<InterviewsState> {
  final InterviewsApi api;

  InterviewsCubit(this.api) : super(const InterviewsLoading());

  Future<void> load() async {
    if (state is! InterviewsLoaded) emit(const InterviewsLoading());
    try {
      // The two lists load together; the invites never stop the interviews from showing
      final results = await Future.wait([api.load(), api.invites()]);
      final previous = state is InterviewsLoaded ? state as InterviewsLoaded : null;
      emit(InterviewsLoaded(
        results[0] as List<Interview>,
        invites: results[1] as List<InterviewInvite>,
        confirming: previous?.confirming ?? const {},
        declining: previous?.declining ?? const {},
        confirmErrors: previous?.confirmErrors ?? const {},
        booking: previous?.booking,
        bookErrors: previous?.bookErrors ?? const {},
      ));
    } catch (e) {
      if (state is! InterviewsLoaded) emit(InterviewsFailed(_message(e)));
    }
  }

  /// Chooses one of an invite's times. Returns true when it is booked; the lists are then reloaded
  /// (the new interview appears, the invite goes). When the invite is no longer open the lists are
  /// reloaded too, so a stale invite disappears instead of failing again.
  Future<bool> book(InterviewInvite invite, int slotIndex) async {
    final current = state;
    if (current is! InterviewsLoaded || current.booking != null) return false;

    emit(current.copyWith(booking: invite.token, bookErrors: {...current.bookErrors}..remove(invite.token)));
    try {
      await api.book(invite.token, slotIndex);
    } catch (e) {
      final latest = state;
      if (latest is InterviewsLoaded) {
        emit(latest.copyWith(clearBooking: true, bookErrors: {...latest.bookErrors, invite.token: _message(e)}));
      }
      // Whatever went wrong, the server's list is the truth (the invite may have been answered or expired)
      await load();
      return false;
    }

    final latest = state;
    if (latest is InterviewsLoaded) emit(latest.copyWith(clearBooking: true));
    await load();
    return true;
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
        (i) => i.copyWith(confirmedAt: now, clearDeclined: true),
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

  /// "I can't attend": the server tells the employer and stops the reminders. A confirmation, if there
  /// was one, no longer stands.
  Future<bool> decline(Interview interview, {String? reason}) async {
    final current = state;
    if (current is! InterviewsLoaded || current.declining.contains(interview.applicationId)) return false;

    emit(current.copyWith(
      declining: {...current.declining, interview.applicationId},
      confirmErrors: {...current.confirmErrors}..remove(interview.applicationId),
    ));
    try {
      await api.decline(interview.applicationId, reason: reason);
      final now = DateTime.now();
      _update(
        interview.applicationId,
        (i) => i.copyWith(declinedAt: now, clearConfirmed: true),
        done: (s) => s.copyWith(declining: {...s.declining}..remove(interview.applicationId)),
      );
      return true;
    } catch (e) {
      final latest = state;
      if (latest is InterviewsLoaded) {
        emit(latest.copyWith(
          declining: {...latest.declining}..remove(interview.applicationId),
          confirmErrors: {...latest.confirmErrors, interview.applicationId: _message(e)},
        ));
      }
      return false;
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
