import 'dart:convert';
import 'dart:typed_data';

import 'package:ajiriwa/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(jsonEncode({'ok': true}), 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }

  @override
  void close({bool force = false}) {}
}

class _Storage implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value(null);
}

void main() {
  test('every request says which language the app is showing', () async {
    final adapter = _Adapter();
    var language = 'sw';
    final api = ApiClient(
      dio: Dio()..httpClientAdapter = adapter,
      secureStorage: _Storage(),
      languageCode: () => language,
    );

    await api.get('/jobs');
    language = 'en';
    await api.post('/pre-apply-analysis', data: {});

    expect(adapter.requests[0].headers['X-App-Language'], 'sw');
    expect(adapter.requests[1].headers['X-App-Language'], 'en');
  });

  test('without a language nothing is sent', () async {
    final adapter = _Adapter();
    final api = ApiClient(dio: Dio()..httpClientAdapter = adapter, secureStorage: _Storage());

    await api.get('/jobs');

    expect(adapter.requests.single.headers.containsKey('X-App-Language'), isFalse);
  });
}
