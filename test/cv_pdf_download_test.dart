import 'dart:convert';
import 'dart:typed_data';

import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/resume/data/cv_pdf_download.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers each request with the next reply in the list.
class _Replies implements HttpClientAdapter {
  final List<ResponseBody Function()> replies;
  final requests = <RequestOptions>[];
  _Replies(this.replies);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return replies[requests.length - 1]();
  }

  @override
  void close({bool force = false}) {}
}

class _Storage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value(null);
}

ResponseBody _pdf() => ResponseBody.fromBytes(
      utf8.encode('%PDF-1.7 test'),
      200,
      headers: {
        'content-type': ['application/pdf'],
        'content-disposition': ['attachment; filename=peter-mgembe-cv.pdf'],
      },
    );

ResponseBody _preparing() => ResponseBody.fromString(
      jsonEncode({'message': 'Your CV is being prepared'}),
      202,
      headers: {'content-type': ['application/json']},
    );

ApiClient _client(_Replies adapter) =>
    ApiClient(dio: Dio()..httpClientAdapter = adapter, secureStorage: _Storage());

void main() {
  test('the PDF comes back with the name the server gave it', () async {
    final adapter = _Replies([_pdf]);
    final file = await fetchCvPdf(_client(adapter), 'https://example.test/api/v1/my-resume/download?candidate_id=7');

    expect(file, isNotNull);
    expect(file!.name, 'peter-mgembe-cv.pdf');
    expect(String.fromCharCodes(file.bytes.take(4)), '%PDF');
  });

  test('while the server is still making it, it asks again', () async {
    final adapter = _Replies([_preparing, _preparing, _pdf]);
    final file = await fetchCvPdf(_client(adapter), 'https://example.test/d', interval: Duration.zero);

    expect(file, isNotNull);
    expect(adapter.requests, hasLength(3));
  });

  test('not ready after the last try is null, not an endless wait', () async {
    final adapter = _Replies(List.filled(3, _preparing));
    final file = await fetchCvPdf(_client(adapter), 'https://example.test/d', attempts: 3, interval: Duration.zero);

    expect(file, isNull);
    expect(adapter.requests, hasLength(3));
  });

  test('the PDF is fetched as bytes by the app, not opened as a link', () async {
    final adapter = _Replies([_pdf]);
    await fetchCvPdf(_client(adapter), 'https://example.test/d');

    expect(adapter.requests.single.responseType, ResponseType.bytes);
  });

  group('file name from the header', () {
    test('plain and quoted', () {
      expect(fileNameFrom('attachment; filename=a-cv.pdf'), 'a-cv.pdf');
      expect(fileNameFrom('attachment; filename="a b-cv.pdf"'), 'a b-cv.pdf');
    });
    test('missing or odd falls back to a pdf name', () {
      expect(fileNameFrom(null), 'cv.pdf');
      expect(fileNameFrom('attachment'), 'cv.pdf');
      expect(fileNameFrom('attachment; filename=cv'), 'cv.pdf');
    });
  });
}
