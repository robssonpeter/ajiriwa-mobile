import 'package:ajiriwa/core/analytics/activity_tracker.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Api implements ApiClient {
  final sent = <Map<String, dynamic>>[];
  bool fail = false;

  @override
  Future<dynamic> post(String path, {dynamic data, Map<String, dynamic>? headers, Duration? receiveTimeout, void Function(int sent, int total)? onSendProgress}) async {
    if (fail) throw Exception('offline');
    sent.add(Map<String, dynamic>.from(data as Map));
    return {'accepted': 1};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Api api;
  final tracker = ActivityTracker.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tracker.resetForTest();
    api = _Api();
    await tracker.init(api: api);
  });

  tearDown(tracker.resetForTest);

  test('events queue and go out as one batch with the install and session', () async {
    tracker.track('job_search', props: {'query': 'developer', 'category': true, 'skip': null});
    tracker.screen('/job/:slug');
    tracker.screen('/job/:slug'); // the same screen again is not counted twice
    await tracker.flush();

    expect(api.sent, hasLength(1));
    final batch = api.sent.single;
    expect(batch['install_id'], isNotEmpty);
    expect(batch['session_id'], isNotEmpty);
    final names = (batch['events'] as List).map((e) => e['name']).toList();
    expect(names, ['app_opened', 'job_search', 'screen_view']);
    expect((batch['events'] as List)[1]['props'], {'query': 'developer', 'category': true});
    expect(tracker.queuedForTest, isEmpty);
  });

  test('offline: nothing is lost, it goes with the next send', () async {
    api.fail = true;
    tracker.track('job_saved', props: {'job_id': 5});
    await tracker.flush();
    expect(tracker.queuedForTest.map((e) => e['name']), contains('job_saved'));

    api.fail = false;
    await tracker.flush();
    expect((api.sent.single['events'] as List).map((e) => e['name']), contains('job_saved'));
  });

  test('a batch being sent is no longer in the saved queue (no double counting after a restart)', () async {
    tracker.track('job_viewed', props: {'job_id': 1});
    final sending = tracker.flush();
    // While the request is in flight, a restart would restore only what is not being sent.
    expect(tracker.queuedForTest, isEmpty);
    await sending;
    expect(api.sent, hasLength(1));
  });
}
