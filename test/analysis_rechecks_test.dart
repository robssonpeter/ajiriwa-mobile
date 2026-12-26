import 'package:ajiriwa/core/error/exceptions.dart';
import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/core/network/network_info.dart';
import 'package:ajiriwa/features/jobs/data/datasources/job_data_source_impl.dart';
import 'package:ajiriwa/features/jobs/data/repositories/job_repository_impl.dart';
import 'package:ajiriwa/features/jobs/data/models/pre_apply_analysis_model.dart';
import 'package:ajiriwa/features/jobs/domain/entities/pre_apply_analysis.dart';
import 'package:ajiriwa/features/jobs/domain/repositories/job_repository.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/pre_apply_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

/// The server's GET /pre-apply-analysis reply for a job analysed before.
final _stored = {
  'id': 5,
  'score': 54,
  'analysis': {
    'screening_score': 54,
    'free_rechecks_left': 0,
    'unlimited_rechecks': false,
    'fixes': [
      {'id': 'f1', 'target': 'cv_summary', 'title': 'Lead with sales', 'after': 'Text'},
    ],
  },
  'analyzed_at': '2026-12-24T10:12:00+00:00',
};

class _Repo implements JobRepository {
  Either<Failure, PreApplyAnalysis> run = const Left(FeatureLockedFailure('Subscription required'));

  @override
  Future<Either<Failure, PreApplyAnalysis?>> getAnalysis(String jobSlug) async =>
      Right(PreApplyAnalysisModel.fromJson(_stored));

  @override
  Future<Either<Failure, PreApplyAnalysis>> analyzeApplication({
    required String jobSlug,
    String? coverLetter,
    Map<String, dynamic>? screeningResponses,
    int? cvOptimizationId,
  }) async =>
      run;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The real API answer to a re-check with the re-checks used up: 403 subscription_required, which
/// ApiClient turns into a FeatureLockedException.
class _LockedServer implements ApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async => _stored;

  @override
  Future<dynamic> post(String path, {dynamic data, Map<String, dynamic>? headers, Duration? receiveTimeout, void Function(int sent, int total)? onSendProgress}) async =>
      throw FeatureLockedException('Subscription required');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

void main() {
  test('through the real data layer, a refused re-check keeps the analysis and offers to buy again', () async {
    final repo = JobRepositoryImpl(remoteDataSource: JobDataSourceImpl(apiClient: _LockedServer()), networkInfo: _Online());
    final bloc = PreApplyBloc(jobRepository: repo);
    bloc.add(const LoadExistingAnalysisEvent('sales-job'));
    await expectLater(bloc.stream, emitsThrough(isA<PreApplyLoaded>()));

    bloc.add(const RunAnalysisEvent(jobSlug: 'sales-job'));
    final next = await bloc.stream.firstWhere((s) => s is PreApplyLoaded || s is PreApplyError);
    expect(next, isA<PreApplyLoaded>(), reason: 'it showed "Analysis failed: FeatureLockedException"');
    expect((next as PreApplyLoaded).recheckLocked, isTrue);
    expect(next.analysis.score, 54);
    await bloc.close();
  });

  test('a stored analysis reads with its score, fixes and re-checks left (it showed 0/100)', () {
    final a = PreApplyAnalysisModel.fromJson(_stored);
    expect(a.score, 54);
    expect(a.fixes.single.id, 'f1');
    expect(a.freeRechecksLeft, 0);
    expect(a.unlimitedRechecks, isFalse);
    expect(a.analyzedAt, isNotNull);
  });

  test('when the re-checks are used up, the last analysis stays with the offer to buy again', () async {
    final bloc = PreApplyBloc(jobRepository: _Repo());
    bloc.add(const LoadExistingAnalysisEvent('sales-job'));
    await expectLater(bloc.stream, emitsThrough(isA<PreApplyLoaded>()));

    bloc.add(const RunAnalysisEvent(jobSlug: 'sales-job'));
    final refused = await bloc.stream.firstWhere((s) => s is PreApplyLoaded) as PreApplyLoaded;
    expect(refused.recheckLocked, isTrue);
    expect(refused.analysis.score, 54);
    await bloc.close();
  });
}
