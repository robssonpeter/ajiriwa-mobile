import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/jobs/data/draft_application_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements ApiClient {
  dynamic getResult;
  Object? getError;
  final posts = <Map<String, dynamic>>[];
  Object? postError;
  Map<String, dynamic>? lastQuery;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    lastQuery = queryParameters;
    if (getError != null) throw getError!;
    return getResult;
  }

  @override
  Future<dynamic> post(String path, {dynamic data, Map<String, dynamic>? headers, Duration? receiveTimeout, void Function(int sent, int total)? onSendProgress}) async {
    if (postError != null) throw postError!;
    posts.add({'path': path, ...(data as Map<String, dynamic>)});
    return {'saved': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('the saved letter for the job comes back', () async {
    final api = _Api()..getResult = {'cover_letter': '<p>Dear team</p>', 'screening_responses': {}};

    expect(await DraftApplicationApi(apiClient: api).coverLetter(7), '<p>Dear team</p>');
    expect(api.lastQuery, {'job_id': 7});
  });

  test('no draft (nothing, or an empty letter) means an empty editor', () async {
    expect(await DraftApplicationApi(apiClient: _Api()).coverLetter(7), isNull);
    expect(await DraftApplicationApi(apiClient: _Api()..getResult = {'cover_letter': '<p> </p>'}).coverLetter(7), isNull);
    expect(await DraftApplicationApi(apiClient: _Api()..getResult = {'cover_letter': null}).coverLetter(7), isNull);
  });

  test('a draft that cannot be read never breaks the form', () async {
    final api = _Api()..getError = Exception('offline');

    expect(await DraftApplicationApi(apiClient: api).coverLetter(7), isNull);
  });

  test('saving sends the job and the letter', () async {
    final api = _Api();

    await DraftApplicationApi(apiClient: api).saveCoverLetter(7, '<p>Hi</p>');

    expect(api.posts, [
      {'path': '/draft-application/cover-letter', 'job_id': 7, 'cover_letter': '<p>Hi</p>'},
    ]);
  });

  test('a save that fails is silent', () async {
    final api = _Api()..postError = Exception('offline');

    await DraftApplicationApi(apiClient: api).saveCoverLetter(7, '<p>Hi</p>');
  });
}
