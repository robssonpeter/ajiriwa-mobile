import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/assistant_api.dart';
import '../domain/assistant_models.dart';
import '../../../core/analytics/activity_tracker.dart';

/// Why a reply failed, so the screen can say it in the app's language.
enum AssistantError { offline, busy, failed }

/// One bubble: the user's message, or the assistant's reply with the cards it showed.
class ChatEntry {
  final bool fromUser;
  final String text;
  final List<AssistantCard> cards;
  final List<AssistantOption> options;
  final List<String> followUp;
  final AssistantLink? link;
  final int? eventId;

  /// Text agreed for the analysis fix the chat was opened on, ready to use.
  final String? fixText;

  /// The 👍/👎 the user gave, if any.
  final bool? helpful;

  /// Still arriving.
  final bool streaming;

  const ChatEntry({
    required this.fromUser,
    this.text = '',
    this.cards = const [],
    this.options = const [],
    this.followUp = const [],
    this.link,
    this.eventId,
    this.fixText,
    this.helpful,
    this.streaming = false,
  });

  ChatEntry copyWith({
    String? text,
    List<AssistantCard>? cards,
    List<AssistantOption>? options,
    List<String>? followUp,
    AssistantLink? link,
    int? eventId,
    String? fixText,
    bool? helpful,
    bool? streaming,
  }) =>
      ChatEntry(
        fromUser: fromUser,
        text: text ?? this.text,
        cards: cards ?? this.cards,
        options: options ?? this.options,
        followUp: followUp ?? this.followUp,
        link: link ?? this.link,
        eventId: eventId ?? this.eventId,
        fixText: fixText ?? this.fixText,
        helpful: helpful ?? this.helpful,
        streaming: streaming ?? this.streaming,
      );

  bool get isEmpty => text.trim().isEmpty && cards.isEmpty;
}

class AssistantState {
  final List<ChatEntry> entries;

  /// A reply is on its way.
  final bool busy;

  /// The tool running right now (for "Looking for jobs…"), if any.
  final String? tool;

  final AssistantError? error;

  const AssistantState({this.entries = const [], this.busy = false, this.tool, this.error});

  AssistantState copyWith({List<ChatEntry>? entries, bool? busy, String? tool, AssistantError? error}) =>
      AssistantState(
        entries: entries ?? this.entries,
        busy: busy ?? this.busy,
        tool: tool,
        error: error,
      );
}

/// The conversation with the Ajiriwa assistant. One per app run (a singleton), so closing the
/// chat and coming back keeps it; it starts over for a different signed-in user.
class AssistantCubit extends Cubit<AssistantState> {
  final AssistantApi api;
  final String Function() language;

  String _sessionId = _newSessionId();
  int? _ownerId;
  CancelToken? _cancel;
  String? _lastQuestion;
  AssistantScreenContext? _lastScreen;

  AssistantCubit({required this.api, required this.language}) : super(const AssistantState());

  /// Starts over when someone else signed in since the conversation began.
  void ensureOwner(int? userId) {
    if (_ownerId != userId) {
      _ownerId = userId;
      reset();
    }
  }

  void reset() {
    _cancel?.cancel();
    _cancel = null;
    _sessionId = _newSessionId();
    _lastQuestion = null;
    emit(const AssistantState());
  }

  Future<void> send(String text, {AssistantScreenContext? screen}) async {
    ActivityTracker.instance.track('assistant_message', props: {'from': screen?.path ?? ''});
    final question = text.trim();
    if (question.isEmpty || state.busy) return;
    _lastQuestion = question;
    _lastScreen = screen;

    final history = [
      for (final e in state.entries)
        if (e.text.trim().isNotEmpty) AssistantTurn(e.fromUser ? 'user' : 'assistant', e.text),
      AssistantTurn('user', question),
    ];

    emit(AssistantState(
      entries: [
        ...state.entries,
        ChatEntry(fromUser: true, text: question),
        const ChatEntry(fromUser: false, streaming: true),
      ],
      busy: true,
    ));

    final cancel = _cancel = CancelToken();
    var text0 = '';
    try {
      await for (final frame in api.chat(
        history: history,
        language: language(),
        sessionId: _sessionId,
        screen: screen,
        cancelToken: cancel,
      )) {
        if (cancel.isCancelled) break;
        switch (frame) {
          case EventFrame(:final eventId):
            _updateReply((e) => e.copyWith(eventId: eventId));
          case TextFrame(:final text):
            text0 += text;
            _updateReply((e) => e.copyWith(text: visibleWhileStreaming(text0)), tool: null);
          case ResetFrame():
            text0 = '';
            _updateReply((e) => e.copyWith(text: ''));
          case ToolFrame(:final tool):
            _updateReply((e) => e, tool: tool);
          case CardFrame(:final card):
            _updateReply((e) => e.copyWith(cards: [...e.cards, card]), tool: state.tool);
          case ErrorFrame():
            _finish(error: AssistantError.failed);
            return;
          case DoneFrame(:final reply, :final error):
            if (reply != null) {
              _updateReply((e) => e.copyWith(
                    text: reply.text,
                    options: reply.options,
                    followUp: reply.followUp,
                    link: reply.link,
                    fixText: reply.fixText,
                  ));
            }
            _finish(error: error != null ? AssistantError.failed : null);
            return;
        }
      }
      // The stream ended without "done" (cut off): keep what arrived.
      _finish(error: _reply?.isEmpty ?? true ? AssistantError.failed : null);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        _finish();
        return;
      }
      _finish(error: _errorFor(e));
    } catch (_) {
      _finish(error: AssistantError.failed);
    }
  }

  /// Asks the last question again after a failure.
  Future<void> retry() async {
    final question = _lastQuestion;
    if (question == null || state.busy) return;
    // Drop the failed exchange: the question is sent again with the same context.
    final entries = [...state.entries];
    while (entries.isNotEmpty && !(entries.last.fromUser && entries.last.text == question)) {
      entries.removeLast();
    }
    if (entries.isNotEmpty) entries.removeLast();
    emit(AssistantState(entries: entries));
    await send(question, screen: _lastScreen);
  }

  void stop() {
    _cancel?.cancel();
    _finish();
  }

  Future<void> rate(int index, bool helpful) async {
    final entry = state.entries.elementAtOrNull(index);
    final eventId = entry?.eventId;
    if (entry == null || eventId == null || entry.helpful != null) return;
    final entries = [...state.entries]..[index] = entry.copyWith(helpful: helpful);
    emit(state.copyWith(entries: entries, busy: state.busy, tool: state.tool, error: state.error));
    try {
      await api.feedback(eventId, helpful);
    } catch (_) {
      // Feedback is best effort.
    }
  }

  ChatEntry? get _reply {
    final last = state.entries.lastOrNull;
    return last != null && !last.fromUser ? last : null;
  }

  void _updateReply(ChatEntry Function(ChatEntry) change, {String? tool}) {
    final reply = _reply;
    if (reply == null) return;
    final entries = [...state.entries]..[state.entries.length - 1] = change(reply);
    emit(AssistantState(entries: entries, busy: true, tool: tool));
  }

  void _finish({AssistantError? error}) {
    _cancel = null;
    var entries = [...state.entries];
    final reply = _reply;
    if (reply != null) {
      if (reply.isEmpty) {
        entries.removeLast();
      } else {
        entries[entries.length - 1] = reply.copyWith(streaming: false);
      }
    }
    if (isClosed) return;
    emit(AssistantState(entries: entries, error: error));
  }

  static AssistantError _errorFor(DioException e) {
    if (e.response?.statusCode == 429) return AssistantError.busy;
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
        return AssistantError.offline;
      default:
        return AssistantError.failed;
    }
  }

  static String _newSessionId() {
    final r = Random.secure();
    return 'app-${List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  }
}
