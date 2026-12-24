import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/jobs/domain/repositories/job_repository.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_state.dart';
import 'package:ajiriwa/features/payments/data/payments_api.dart';
import 'package:ajiriwa/features/payments/presentation/unlock_feature.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

const _usedUp = 'You have used the 5 free rewrites that come with the letter you bought for this job. '
    'Buy it again for a new letter and 5 more rewrites, or edit it yourself.';

class _Repo implements JobRepository {
  final Failure failure;
  _Repo(this.failure);

  @override
  Future<Either<Failure, Map<String, dynamic>>> generateCoverLetter({
    required int jobId,
    String? startingPoint,
    String? refineInstructions,
    int? candidateId,
    bool acknowledgeMismatch = false,
    String? progressId,
    bool? useOptimizedCv,
    int? cvOptimizationId,
  }) async =>
      Left(failure);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<ApplyState> _ask(Failure failure) async {
  final bloc = ApplyBloc(jobRepository: _Repo(failure));
  final states = <ApplyState>[];
  final sub = bloc.stream.listen(states.add);
  bloc.add(const CoverLetterGenerated(jobId: 1, refineInstructions: 'Shorter please'));
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  await bloc.close();
  return states.last;
}

class _NoApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Quote implements PaymentsApi {
  @override
  Future<UnlockQuote> quote(String featureKey, {int? jobId}) async =>
      const UnlockQuote(buyable: true, owned: false, price: 500);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('used-up rewrites end on the buy offer, flagged as such', () async {
    final state = await _ask(const FeatureLockedFailure(_usedUp, 'rewrite_limit'));

    expect(state, isA<CoverLetterLocked>());
    expect((state as CoverLetterLocked).rewritesUsedUp, isTrue);
    expect(state.retry.refineInstructions, 'Shorter please');
  });

  test('a plain plan gate is not mistaken for used-up rewrites', () async {
    final state = await _ask(const FeatureLockedFailure('Subscription required'));

    expect((state as CoverLetterLocked).rewritesUsedUp, isFalse);
  });

  testWidgets('the offer says why and offers to pay again', (tester) async {
    final config = AppConfig(apiClient: _NoApi(), storeBuild: false)..apply({'mode': 'in_app'});
    await tester.pumpWidget(localizedApp(Builder(
      builder: (context) => Scaffold(
        body: ElevatedButton(
          onPressed: () => offerFeatureUnlock(
            context,
            featureKey: 'cover_letter_assistance',
            featureName: 'AI cover letters',
            jobId: 1,
            onSeePlans: () {},
            config: config,
            api: _Quote(),
            reason: _usedUp,
          ),
          child: const Text('go'),
        ),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text(_usedUp), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);
  });
}
