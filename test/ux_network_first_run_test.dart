import 'package:ajiriwa/core/error/exceptions.dart';
import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/core/network/network_info.dart';
import 'package:ajiriwa/core/widgets/slow_loading_notice.dart';
import 'package:ajiriwa/features/dashboard/presentation/widgets/first_run_checklist.dart';
import 'package:ajiriwa/features/jobs/data/datasources/job_data_source.dart';
import 'package:ajiriwa/features/jobs/data/jobs_cache.dart';
import 'package:ajiriwa/features/jobs/data/models/jobs_response_model.dart';
import 'package:ajiriwa/features/jobs/data/repositories/job_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Net implements NetworkInfo {
  bool connected;
  _Net(this.connected);

  @override
  Future<bool> get isConnected async => connected;
}

class _FakeSource implements JobDataSource {
  Object? failWith;
  Map<String, dynamic>? cached;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<JobsResponseModel> getJobs({
    String? query,
    String? location,
    String? jobType,
    int? category,
    int? industry,
    int? minSalary,
    int? maxSalary,
    int? page,
    int? perPage,
  }) async {
    if (failWith != null) throw failWith!;
    return JobsResponseModel.fromJson(_page('Fresh job'));
  }

  @override
  Future<JobsResponseModel?> getCachedJobs() async => cached == null ? null : JobsResponseModel.fromJson(cached!);
}

Map<String, dynamic> _page(String title) => {
      'data': [
        {'id': 1, 'slug': 'a', 'title': title, 'location': 'Dar', 'job_type': 'Full-Time', 'posted_timeago': 'now'},
      ],
      'sponsored_jobs': <dynamic>[],
      'meta': {'page': 1, 'per_page': 10, 'total': 1, 'has_more': false},
    };

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('JobsCache', () {
    test('only the plain first page is worth keeping', () {
      expect(JobsCache.isFirstPage(), isTrue);
      expect(JobsCache.isFirstPage(page: 1), isTrue);
      expect(JobsCache.isFirstPage(query: 'driver'), isFalse);
      expect(JobsCache.isFirstPage(page: 2), isFalse);
      expect(JobsCache.isFirstPage(jobType: 'Contract'), isFalse);
    });

    test('keeps, returns and clears the page', () async {
      expect(await JobsCache.read(), isNull);
      await JobsCache.save(_page('Saved job'));
      expect((await JobsCache.read())!['data'], isNotEmpty);
      await JobsCache.clear();
      expect(await JobsCache.read(), isNull);
    });
  });

  group('jobs repository without a connection', () {
    test('serves the jobs kept on the phone, marked as such', () async {
      final source = _FakeSource()..cached = _page('Old job');
      final repo = JobRepositoryImpl(remoteDataSource: source, networkInfo: _Net(false));

      final result = await repo.getJobs();

      final response = result.getOrElse(() => throw StateError('expected jobs'));
      expect(response.fromCache, isTrue);
      expect(response.jobs.single.title, 'Old job');
    });

    test('also falls back when the request times out', () async {
      final source = _FakeSource()
        ..failWith = NetworkException('Connection timeout')
        ..cached = _page('Old job');
      final repo = JobRepositoryImpl(remoteDataSource: source, networkInfo: _Net(true));

      final response = (await repo.getJobs()).getOrElse(() => throw StateError('expected jobs'));
      expect(response.fromCache, isTrue);
    });

    test('a search is never answered from the phone', () async {
      final source = _FakeSource()..cached = _page('Old job');
      final repo = JobRepositoryImpl(remoteDataSource: source, networkInfo: _Net(false));

      final result = await repo.getJobs(query: 'driver');

      expect(result.isLeft(), isTrue);
      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) {});
    });

    test('with nothing kept it reports the missing connection', () async {
      final repo = JobRepositoryImpl(remoteDataSource: _FakeSource(), networkInfo: _Net(false));
      expect((await repo.getJobs()).isLeft(), isTrue);
    });

    test('online results are fresh, not from the phone', () async {
      final repo = JobRepositoryImpl(remoteDataSource: _FakeSource(), networkInfo: _Net(true));
      final response = (await repo.getJobs()).getOrElse(() => throw StateError('expected jobs'));
      expect(response.fromCache, isFalse);
      expect(response.jobs.single.title, 'Fresh job');
    });
  });

  group('SlowLoadingNotice', () {
    testWidgets('says nothing at first, then offers to try again', (tester) async {
      var retried = false;
      await tester.pumpWidget(localizedApp(
        Scaffold(
          body: SlowLoadingNotice(
            delay: const Duration(seconds: 10),
            onRetry: () => retried = true,
            child: const Text('loading'),
          ),
        ),
      ));

      expect(find.textContaining('Slow connection'), findsNothing);

      await tester.pump(const Duration(seconds: 11));
      expect(find.textContaining('Slow connection'), findsOneWidget);
      expect(find.text('loading'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
    });
  });

  group('FirstRunChecklist', () {
    Future<void> pump(WidgetTester tester, {bool profile = false, bool alert = false, List<String>? taps}) {
      return tester.pumpWidget(localizedApp(
        Scaffold(
          body: FirstRunChecklist(
            profileDone: profile,
            alertDone: alert,
            onProfile: () => taps?.add('profile'),
            onAlert: () => taps?.add('alert'),
            onApply: () => taps?.add('apply'),
          ),
        ),
      ));
    }

    testWidgets('lists three steps and counts the finished ones', (tester) async {
      await pump(tester, profile: true);

      expect(find.text('Complete your profile'), findsOneWidget);
      expect(find.text('Set a job alert'), findsOneWidget);
      expect(find.text('Apply for your first job'), findsOneWidget);
      expect(find.text('1 of 3 done'), findsOneWidget);
    });

    testWidgets('each step opens its place', (tester) async {
      final taps = <String>[];
      await pump(tester, taps: taps);

      await tester.tap(find.text('Complete your profile'));
      await tester.tap(find.text('Set a job alert'));
      await tester.tap(find.text('Apply for your first job'));

      expect(taps, ['profile', 'alert', 'apply']);
    });

    test('remembers that an alert was created', () async {
      expect(await FirstRunProgress.hasCreatedAlert(), isFalse);
      await FirstRunProgress.markAlertCreated();
      expect(await FirstRunProgress.hasCreatedAlert(), isTrue);
    });
  });
}
