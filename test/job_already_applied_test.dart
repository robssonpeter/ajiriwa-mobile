import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/applications/data/models/application_details_model.dart';
import 'package:ajiriwa/features/applications/domain/entities/application_details.dart';
import 'package:ajiriwa/features/applications/domain/repositories/application_repository.dart';
import 'package:ajiriwa/features/applications/presentation/bloc/application_details_bloc.dart';
import 'package:ajiriwa/features/applications/presentation/screens/application_details_screen.dart';
import 'package:ajiriwa/features/jobs/data/models/job_details_model.dart';
import 'package:dartz/dartz.dart';
import 'package:ajiriwa/features/jobs/domain/entities/job_details.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/job_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/job_state.dart';
import 'package:ajiriwa/features/jobs/domain/repositories/job_repository.dart';
import 'package:ajiriwa/features/jobs/presentation/widgets/apply_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// What GET /job/{slug} sends for a signed-in person (trimmed)
Map<String, dynamic> _job({bool? isApplied, int? applicationId, bool? isSaved}) => {
      'id': 3,
      'slug': 'sales-officer',
      'title': 'Sales Officer',
      'deadline': '2099-01-01',
      'apply_method': 'ajiriwa',
      'company': {'id': 2, 'name': 'Ajiriwa Network'},
      'type': {'id': 1, 'name': 'Full time'},
      if (isApplied != null) 'is_applied': isApplied,
      if (applicationId != null) 'application_id': applicationId,
      if (isSaved != null) 'is_saved': isSaved,
    };

JobDetails _details(Map<String, dynamic> json) => JobDetailsModel.fromJson(json).toEntity();

class _Repo implements JobRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('the job from the server', () {
    test('is_applied and application_id are read', () {
      final job = _details(_job(isApplied: true, applicationId: 9952));
      expect(job.applied, isTrue);
      expect(job.applicationId, 9952);
    });

    test('a draft (is_applied false, but an application id) is not applied', () {
      final job = _details(_job(isApplied: false, applicationId: 9952));
      expect(job.applied, isFalse);
    });

    test('a guest gets neither', () {
      final job = _details(_job());
      expect(job.applied, isFalse);
      expect(job.applicationId, isNull);
      expect(job.isSaved, isFalse);
    });

    test('is_saved is read', () {
      expect(_details(_job(isSaved: true)).isSaved, isTrue);
    });
  });

  test('applying marks the loaded job as applied, with the new application', () async {
    final bloc = JobBloc(jobRepository: _Repo());
    bloc.emit(JobLoaded(_details(_job(isApplied: false))));
    bloc.add(const JobAppliedEvent(9960));
    await Future<void>.delayed(Duration.zero);

    final job = (bloc.state as JobLoaded).jobDetails;
    expect(job.applied, isTrue);
    expect(job.applicationId, 9960);
    await bloc.close();
  });

  testWidgets('the job page says it is already applied before anything is tapped', (tester) async {
    await tester.pumpWidget(localizedApp(BlocProvider<ApplyBloc>(
      create: (_) => _FakeApplyBloc(),
      child: Scaffold(body: ApplyButton(jobDetails: _details(_job(isApplied: true, applicationId: 9952)))),
    )));

    expect(find.text('You Have Already Applied'), findsOneWidget);
    expect(find.text('View Application'), findsOneWidget);
    expect(find.text('Apply Now'), findsNothing);
  });

  group('a draft for this job', () {
    setUp(() async {
      await di.sl.reset();
      di.sl.registerSingleton<ApiClient>(_SignedIn());
    });
    tearDown(() => di.sl.reset());

    Future<void> pump(WidgetTester tester, JobDetails job) => tester.pumpWidget(localizedApp(BlocProvider<ApplyBloc>(
          create: (_) => _FakeApplyBloc(),
          child: Scaffold(body: ApplyButton(jobDetails: job)),
        )));

    testWidgets('offers to continue it, not to apply from scratch', (tester) async {
      await pump(tester, _details(_job(isApplied: false, applicationId: 9952)));

      expect(find.text('Continue application'), findsOneWidget);
      expect(find.text('Draft saved'), findsOneWidget);
      expect(find.text('Apply Now'), findsNothing);
    });

    testWidgets('no application at all is a plain Apply Now', (tester) async {
      await pump(tester, _details(_job()));

      expect(find.text('Apply Now'), findsOneWidget);
      expect(find.text('Continue application'), findsNothing);
    });

    testWidgets('a sent application is not called a draft', (tester) async {
      await pump(tester, _details(_job(isApplied: true, applicationId: 9952)));

      expect(find.text('Continue application'), findsNothing);
      expect(find.text('You Have Already Applied'), findsOneWidget);
    });
  });

  test('back from the apply screen, the job is fetched again without the skeleton', () async {
    final repo = _RefreshRepo(_details(_job(isApplied: false, applicationId: 9952)));
    final bloc = JobBloc(jobRepository: repo);
    bloc.emit(JobLoaded(_details(_job())));
    final states = <JobState>[];
    final sub = bloc.stream.listen(states.add);

    bloc.add(const RefreshJobDetailsEvent('sales-officer'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(states.whereType<JobLoading>(), isEmpty);
    expect((bloc.state as JobLoaded).jobDetails.applicationId, 9952);
    await sub.cancel();
    await bloc.close();
  });

  testWidgets('View Application opens that application, not a blank page', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final repo = _AppRepo();
    await di.sl.reset();
    addTearDown(di.sl.reset);
    di.sl.registerFactory<ApplicationDetailsBloc>(() => ApplicationDetailsBloc(applicationRepository: repo));

    await tester.pumpWidget(localizedApp(BlocProvider<ApplyBloc>(
      create: (_) => _FakeApplyBloc(),
      child: Scaffold(body: ApplyButton(jobDetails: _details(_job(isApplied: true, applicationId: 9952)))),
    )));
    await tester.tap(find.text('View Application'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationDetailsScreen), findsOneWidget);
    expect(repo.opened, [9952]);
    expect(find.text('Sales Officer'), findsOneWidget);
  });
}

class _FakeApplyBloc extends Cubit<ApplyState> implements ApplyBloc {
  _FakeApplyBloc() : super(ApplyInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AppRepo implements ApplicationRepository {
  final opened = <int>[];

  @override
  Future<Either<Failure, ApplicationDetails>> getApplicationDetails(int applicationId) async {
    opened.add(applicationId);
    return Right(ApplicationDetailsModel.fromJson({
      'id': applicationId,
      'job_id': 3,
      'candidate_id': 1,
      'status': 1,
      'job': {'id': 3, 'title': 'Sales Officer', 'company': {'id': 2, 'name': 'Ajiriwa Network'}},
    }));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _RefreshRepo implements JobRepository {
  final JobDetails job;
  _RefreshRepo(this.job);

  @override
  Future<Either<Failure, JobDetails>> getJobDetails(String slug) async => Right(job);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _SignedIn implements ApiClient {
  @override
  Future<String?> getToken() async => 'token';

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
