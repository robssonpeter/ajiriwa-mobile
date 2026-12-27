import '../../../core/network/screenshot_demo.dart';
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/assistant_models.dart';

/// What the screen is about when the assistant is opened, so it can answer "this job" questions.
/// [path] is the matching website path: the server's skills route on it.
class AssistantScreenContext {
  final String path;
  final String? title;
  final Map<String, dynamic>? data;

  const AssistantScreenContext({required this.path, this.title, this.data});

  Map<String, dynamic> toJson() => {
        'path': path,
        if (title != null) 'title': title,
        if (data != null && data!.isNotEmpty) 'data': data,
      };
}

/// One text turn of the conversation as the server reads it.
class AssistantTurn {
  final String role; // 'user' | 'assistant'
  final String content;

  const AssistantTurn(this.role, this.content);

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

/// Talks to POST /assistant/chat, which streams NDJSON frames (see [AssistantFrame]).
abstract class AssistantApi {
  Stream<AssistantFrame> chat({
    required List<AssistantTurn> history,
    required String language,
    required String sessionId,
    AssistantScreenContext? screen,
    CancelToken? cancelToken,
  });

  Future<void> feedback(int eventId, bool helpful);
}

class AssistantApiImpl implements AssistantApi {
  final ApiClient api;

  AssistantApiImpl(this.api);

  @override
  Stream<AssistantFrame> chat({
    required List<AssistantTurn> history,
    required String language,
    required String sessionId,
    AssistantScreenContext? screen,
    CancelToken? cancelToken,
  }) async* {
    final response = await api.dio.post<ResponseBody>(
      '/assistant/chat',
      data: {
        // The server keeps the last turns anyway; no need to send a long chat every time.
        'messages': history.length > 40
            ? history.sublist(history.length - 40).map((t) => t.toJson()).toList()
            : history.map((t) => t.toJson()).toList(),
        'context': {
          'language': language,
          if (screen != null) 'screen': screen.toJson(),
        },
      },
      cancelToken: cancelToken,
      options: Options(
        responseType: ResponseType.stream,
        // A cover letter step can take a minute; the server sends keep-alive pings.
        receiveTimeout: const Duration(minutes: 4),
        headers: {'Accept': 'application/x-ndjson', 'X-Session-ID': sessionId},
      ),
    );

    final body = response.data;
    if (body == null) return;
    yield* framesFrom(body.stream.cast<List<int>>());
  }

  @override
  Future<void> feedback(int eventId, bool helpful) async {
    await api.post('/assistant/feedback', data: {'event_id': eventId, 'rating': helpful});
  }
}

/// Splits a byte stream into NDJSON lines and reads each as a frame.
Stream<AssistantFrame> framesFrom(Stream<List<int>> bytes) async* {
  final lines = bytes.transform(utf8.decoder).transform(const LineSplitter());
  await for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || !trimmed.startsWith('{')) continue;
    try {
      var json = jsonDecode(trimmed);
      // Store screenshots only: the stream skips Dio's response interceptor, so demo names here too.
      if (screenshotDemo) json = demoize(json);
      if (json is Map<String, dynamic>) {
        final frame = AssistantFrame.fromJson(json);
        if (frame != null) yield frame;
      }
    } catch (_) {
      // A broken line: skip it rather than end the conversation.
    }
  }
}
