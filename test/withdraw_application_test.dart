import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/features/applications/data/models/application_details_model.dart';
import 'package:ajiriwa/features/applications/domain/entities/application_details.dart';
import 'package:ajiriwa/features/applications/domain/repositories/application_repository.dart';
import 'package:ajiriwa/features/applications/presentation/bloc/application_details_bloc.dart';
import 'package:ajiriwa/features/applications/presentation/bloc/application_details_event.dart';
import 'package:ajiriwa/features/applications/presentation/bloc/application_details_state.dart';
import 'package:ajiriwa/features/applications/presentation/screens/application_details_screen.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

ApplicationDetails _details({Object? canWithdraw}) => ApplicationDetailsModel.fromJson({
      'id': 7,
      'job_id': 3,
      'candidate_id': 1,
      'status': 1,
      'job': {'id': 3, 'title': 'Sales', 'company': {'id': 2, 'name': 'Ajiriwa Network'}},
      if (canWithdraw != null) 'can_withdraw': canWithdraw,
    });

class _Repo implements ApplicationRepository {
  final ApplicationDetails details;
  Failure? withdrawFailure;
  final withdrawn = <int>[];

  _Repo(this.details);

  @override
  Future<Either<Failure, ApplicationDetails>> getApplicationDetails(int applicationId) async => Right(details);

  @override
  Future<Either<Failure, void>> withdrawApplication(int applicationId) async {
    if (withdrawFailure != null) return Left(withdrawFailure!);
    withdrawn.add(applicationId);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<List<ApplicationDetailsState>> _run(_Repo repo, List<ApplicationDetailsEvent> events) async {
  final bloc = ApplicationDetailsBloc(applicationRepository: repo);
  final states = <ApplicationDetailsState>[];
  final sub = bloc.stream.listen(states.add);
  for (final e in events) {
    bloc.add(e);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  await sub.cancel();
  await bloc.close();
  return states;
}

void main() {
  group('can_withdraw from the server', () {
    test('is read as given', () {
      expect(_details(canWithdraw: true).canWithdraw, isTrue);
      expect(_details(canWithdraw: false).canWithdraw, isFalse);
      expect(_details(canWithdraw: 1).canWithdraw, isTrue);
    });

    test('an older server that does not send it means no button', () {
      expect(_details().canWithdraw, isFalse);
    });
  });

  group('withdrawing', () {
    test('success ends on withdrawn', () async {
      final repo = _Repo(_details(canWithdraw: true));

      final states = await _run(repo, [const LoadApplicationDetailsEvent(7), const WithdrawApplicationEvent(7)]);

      expect(repo.withdrawn, [7]);
      expect(states.last, isA<ApplicationWithdrawn>());
      expect(states.whereType<ApplicationWithdrawing>(), isNotEmpty);
    });

    test('a refusal keeps the application on screen and carries the reason', () async {
      final repo = _Repo(_details(canWithdraw: true))
        ..withdrawFailure = const ServerFailure('The employer has already acted on this application, so it can no longer be withdrawn.');

      final states = await _run(repo, [const LoadApplicationDetailsEvent(7), const WithdrawApplicationEvent(7)]);

      final failed = states.last as ApplicationWithdrawFailed;
      expect(failed.applicationDetails.id, 7);
      expect(failed.message, contains('already acted'));
    });

    test('a second attempt after a refusal still has the details to fall back on', () async {
      final repo = _Repo(_details(canWithdraw: true))..withdrawFailure = const ServerFailure('no');

      final states = await _run(repo, [
        const LoadApplicationDetailsEvent(7),
        const WithdrawApplicationEvent(7),
        const WithdrawApplicationEvent(7),
      ]);

      expect(states.last, isA<ApplicationWithdrawFailed>());
    });
  });

  group('the withdraw dialog', () {
    tearDown(() => di.sl.reset());

    testWidgets('confirming it sends the withdrawal', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final repo = _Repo(_details(canWithdraw: true));
      await di.sl.reset();
      di.sl.registerFactory<ApplicationDetailsBloc>(() => ApplicationDetailsBloc(applicationRepository: repo));

      bool? popped;
      await tester.pumpWidget(localizedApp(Builder(
        builder: (context) => TextButton(
          onPressed: () async => popped = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const ApplicationDetailsScreen(applicationId: 7)),
          ),
          child: const Text('open'),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final button = find.widgetWithText(OutlinedButton, 'Withdraw Application');
      await tester.scrollUntilVisible(button, 200);
      await tester.tap(button);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Withdraw'));
      await tester.pumpAndSettle();

      expect(repo.withdrawn, [7]);
      // Back on the list, which drops the withdrawn application
      expect(popped, isTrue);
    });
  });
}
