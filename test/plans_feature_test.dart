import 'package:ajiriwa/features/cv_optimization/domain/entities/subscription_plan.dart';
import 'package:ajiriwa/features/cv_optimization/domain/repositories/cv_optimization_repository.dart';
import 'package:ajiriwa/features/cv_optimization/presentation/bloc/cv_optimization_bloc.dart';
import 'package:ajiriwa/features/cv_optimization/presentation/bloc/cv_optimization_event.dart';
import 'package:ajiriwa/features/cv_optimization/presentation/bloc/cv_optimization_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements CvOptimizationRepository {
  final asked = <String?>[];

  @override
  Future<List<SubscriptionPlan>> getSubscriptionPlans({String? feature}) async {
    asked.add(feature);
    return const [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('asking for the plans that unlock a CV carries what they are for to the server', () async {
    final repo = _Repo();
    final bloc = CvOptimizationBloc(repository: repo);

    bloc.add(const LoadSubscriptionPlans(feature: 'cv_assistant'));
    await expectLater(bloc.stream, emitsThrough(isA<SubscriptionPlansLoaded>()));

    expect(repo.asked, ['cv_assistant']);
  });

  test('without a purpose it asks for the default list', () async {
    final repo = _Repo();
    final bloc = CvOptimizationBloc(repository: repo);

    bloc.add(const LoadSubscriptionPlans());
    await expectLater(bloc.stream, emitsThrough(isA<SubscriptionPlansLoaded>()));

    expect(repo.asked, [null]);
  });
}
