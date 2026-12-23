import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/features/assessments/data/assessments_api.dart';
import 'package:ajiriwa/features/assessments/domain/assessment.dart';
import 'package:ajiriwa/features/assessments/presentation/assessment_take_cubit.dart';
import 'package:ajiriwa/features/assessments/presentation/assessment_take_screen.dart';
import 'package:ajiriwa/features/assessments/presentation/assessments_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/localized_app.dart';

Map<String, dynamic> inviteJson({String token = 't1', String status = 'pending', String? expires, int? score, bool? passed, int? remaining}) => {
      'token': token,
      'status': status,
      'title': 'Accounting test',
      'job_title': 'Accountant',
      'company_name': 'Acme Ltd',
      'company_logo': null,
      'application_id': 7,
      'time_limit_minutes': 30,
      'question_count': 3,
      'pass_score': 60,
      'expires_at': expires ?? DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'seconds_remaining': remaining,
      'score_percent': score,
      'passed': passed,
      'instructions': 'Answer honestly.',
    };

Map<String, dynamic> attemptJson({int seconds = 1800}) => {
      'token': 't1',
      'seconds_remaining': seconds,
      'assessment': {'title': 'Accounting test'},
      'questions': [
        {
          'id': 1,
          'question_text': 'What is 2 + 2?',
          'type': 'mcq',
          'points': 1,
          'is_required': true,
          'options': [
            {'id': 11, 'option_text': 'Three'},
            {'id': 12, 'option_text': 'Four'},
          ],
          'saved_option': null,
          'saved_text': null,
        },
        {
          'id': 2,
          'question_text': 'Explain depreciation.',
          'type': 'short_answer',
          'points': 5,
          'is_required': false,
          'options': [],
          'saved_option': null,
          'saved_text': 'Saved earlier',
        },
      ],
    };

class FakeApi implements AssessmentsApi {
  List<AssessmentInvite> invites = [];
  AssessmentInvite? detail;
  AttemptPayload attempt = AttemptPayload.fromJson(attemptJson());
  final saved = <String>[];
  bool failSave = false;
  bool failSubmit = false;
  bool failStart = false;
  bool endedByViolations = false;
  AttemptResult? savedReturnsResult;
  AttemptResult submitResult = const AttemptResult(scorePercent: 80, passed: true);
  int submits = 0;
  int leaves = 0;

  @override
  Future<List<AssessmentInvite>> list() async => invites;

  @override
  Future<AssessmentInvite> details(String token) async => detail!;

  @override
  Future<AttemptPayload> start(String token) async {
    if (failStart) throw Exception('offline');
    return attempt;
  }

  @override
  Future<AttemptResult?> saveAnswer(String token, int questionId, {int? optionId, String? text}) async {
    if (failSave) throw Exception('offline');
    saved.add('$questionId:${optionId ?? text}');
    return savedReturnsResult;
  }

  @override
  Future<AttemptResult> submit(String token) async {
    submits++;
    if (failSubmit) throw Exception('offline');
    return submitResult;
  }

  @override
  Future<bool> reportLeaving(String token) async {
    leaves++;
    return endedByViolations;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AssessmentInvite invite([Map<String, dynamic>? json]) => AssessmentInvite.fromJson(json ?? inviteJson());

void main() {
  group('AssessmentInvite', () {
    test('can be taken while pending and before its deadline', () {
      expect(invite(inviteJson()).canTake(), isTrue);
      expect(invite(inviteJson(expires: '2020-01-01T00:00:00')).canTake(), isFalse);
    });

    test('an expired or finished one cannot', () {
      expect(invite(inviteJson(status: 'expired')).canTake(), isFalse);
      expect(invite(inviteJson(status: 'completed', score: 90, passed: true)).canTake(), isFalse);
    });

    test('one in progress can always be carried on', () {
      expect(invite(inviteJson(status: 'in_progress', expires: '2020-01-01T00:00:00')).canTake(), isTrue);
    });
  });

  group('written answers waiting for the employer', () {
    test('the server holds the percentage back and gives the multiple-choice result', () {
      final result = AttemptResult.fromJson({
        'completed': true,
        'pending_review': true,
        'score_percent': null,
        'passed': null,
        'mcq_correct': 7,
        'mcq_total': 7,
      });

      expect(result.pendingReview, isTrue);
      expect(result.scorePercent, isNull);
      expect(result.passed, isNull);
      expect((result.mcqCorrect, result.mcqTotal), (7, 7));
    });

    test('a fully marked result carries its percentage as before', () {
      final result = AttemptResult.fromJson({'completed': true, 'pending_review': false, 'score_percent': 80, 'passed': true, 'mcq_correct': 4, 'mcq_total': 5});

      expect(result.pendingReview, isFalse);
      expect(result.scorePercent, 80);
      expect(result.passed, isTrue);
    });

    test('an older server that sends none of the new fields is read as before', () {
      final result = AttemptResult.fromJson({'completed': true, 'score_percent': 50, 'passed': false});

      expect(result.pendingReview, isFalse);
      expect(result.mcqTotal, 0);
      expect(result.scorePercent, 50);
    });

    test('the invitation list carries the same fields', () {
      final invite = AssessmentInvite.fromJson({
        ...inviteJson(status: 'completed'),
        'pending_review': true,
        'mcq_correct': 3,
        'mcq_total': 5,
      });

      expect(invite.pendingReview, isTrue);
      expect(invite.scorePercent, isNull);
      expect((invite.mcqCorrect, invite.mcqTotal), (3, 5));
    });
  });

  test('formatClock', () {
    expect(formatClock(0), '00:00');
    expect(formatClock(65), '01:05');
    expect(formatClock(3725), '1:02:05');
    expect(formatClock(-5), '00:00');
  });

  group('AssessmentTakeCubit', () {
    late FakeApi api;
    late DateTime clock;
    late AssessmentTakeCubit cubit;

    setUp(() {
      api = FakeApi()..detail = invite();
      clock = DateTime(2026, 12, 24, 10);
      cubit = AssessmentTakeCubit(api, 't1', now: () => clock);
    });

    test('loads the instructions first', () async {
      await cubit.load();
      expect(cubit.state.phase, TakePhase.intro);
      expect(cubit.state.invite!.title, 'Accounting test');
    });

    test('starting begins the clock from the server\'s seconds and keeps earlier answers', () async {
      await cubit.load();
      await cubit.begin();

      expect(cubit.state.phase, TakePhase.taking);
      expect(cubit.secondsLeft, 1800);
      expect(cubit.state.answers[2]!.text, 'Saved earlier');

      clock = clock.add(const Duration(seconds: 100));
      expect(cubit.secondsLeft, 1700);
    });

    test('a failed start stays on the instructions, ready to try again', () async {
      await cubit.load();
      api.failStart = true;
      await cubit.begin();

      expect(cubit.state.phase, TakePhase.intro);
      expect(cubit.state.error, isTrue);
    });

    test('a multiple-choice answer is saved at once', () async {
      await cubit.load();
      await cubit.begin();
      await cubit.choose(1, 12);

      expect(api.saved, ['1:12']);
      expect(cubit.state.answers[1]!.optionId, 12);
      expect(cubit.state.answeredCount, 2);
    });

    test('a written answer is saved when moving on, and a failed save is retried later', () async {
      await cubit.load();
      await cubit.begin();
      api.failSave = true;
      cubit.write(2, 'Value falls over time');
      await cubit.flush();
      expect(api.saved, isEmpty);

      api.failSave = false;
      await cubit.flush();
      expect(api.saved, ['2:Value falls over time']);

      await cubit.flush();
      expect(api.saved, hasLength(1), reason: 'saved once, not again');
    });

    test('counts required questions with no answer', () async {
      await cubit.load();
      await cubit.begin();
      expect(cubit.state.missingRequired, 1);
      await cubit.choose(1, 11);
      expect(cubit.state.missingRequired, 0);
    });

    test('submits by itself when the time is up', () async {
      await cubit.load();
      await cubit.begin();

      clock = clock.add(const Duration(minutes: 31));
      cubit.checkTime();
      await Future<void>.delayed(Duration.zero);

      expect(api.submits, 1);
      expect(cubit.state.phase, TakePhase.done);
    });

    test('a test that has already run out when reopened is submitted straight away', () async {
      api.attempt = AttemptPayload.fromJson(attemptJson(seconds: 0));
      await cubit.load();
      await cubit.begin();
      await Future<void>.delayed(Duration.zero);

      expect(api.submits, 1);
      expect(cubit.state.phase, TakePhase.done);
    });

    test('submitting sends unsaved answers first, then shows the score', () async {
      await cubit.load();
      await cubit.begin();
      cubit.write(2, 'Late answer');

      await cubit.submit();

      expect(api.saved, ['2:Late answer']);
      expect(cubit.state.phase, TakePhase.done);
      expect(cubit.state.result!.scorePercent, 80);
    });

    test('a failed submit can be retried', () async {
      await cubit.load();
      await cubit.begin();
      api.failSubmit = true;

      await cubit.submit();
      expect(cubit.state.phase, TakePhase.submitting);
      expect(cubit.state.error, isTrue);

      api.failSubmit = false;
      await cubit.submit();
      expect(cubit.state.phase, TakePhase.done);
    });

    test('the server ending the test while saving is shown as done', () async {
      await cubit.load();
      await cubit.begin();
      api.savedReturnsResult = const AttemptResult(scorePercent: 40, endedByServer: true);

      await cubit.choose(1, 11);

      expect(cubit.state.phase, TakePhase.done);
      expect(cubit.state.result!.endedByServer, isTrue);
    });

    test('leaving the app is reported; too many times ends the test', () async {
      await cubit.load();
      await cubit.begin();

      await cubit.reportLeaving();
      expect(api.leaves, 1);
      expect(cubit.state.phase, TakePhase.taking);

      api.endedByViolations = true;
      await cubit.reportLeaving();
      expect(cubit.state.phase, TakePhase.done);
      expect(cubit.state.leftTooOften, isTrue);
    });

    test('nothing is reported when the test is not running', () async {
      await cubit.load();
      await cubit.reportLeaving();
      expect(api.leaves, 0);
    });
  });

  group('screens', () {
    late FakeApi api;

    setUp(() async {
      await di.sl.reset();
      api = FakeApi()..detail = invite();
      di.sl.registerSingleton<AssessmentsApi>(api);
    });

    Future<void> pump(WidgetTester tester, Widget home, {Locale locale = const Locale('en')}) async {
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => home),
        GoRoute(path: '/assessments/:token', builder: (_, s) => AssessmentTakeScreen(token: s.pathParameters['token']!)),
      ]);
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: testLocalizationsDelegates,
        supportedLocales: testSupportedLocales,
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('the list groups to do, done and expired', (tester) async {
      api.invites = [
        invite(inviteJson(token: 'a')),
        invite(inviteJson(token: 'b', status: 'completed', score: 85, passed: true)),
        invite(inviteJson(token: 'c', status: 'expired')),
      ];
      await pump(tester, const AssessmentsScreen());

      expect(find.text('To do'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Expired'), findsNWidgets(2), reason: 'the group heading and the card badge');
      expect(find.text('Your score: 85%'), findsOneWidget);
    });

    testWidgets('an empty list explains itself, in Swahili too', (tester) async {
      await pump(tester, const AssessmentsScreen(), locale: const Locale('sw'));
      expect(find.text('Bado huna jaribio'), findsOneWidget);
    });

    testWidgets('the instructions come first, then the test with its clock', (tester) async {
      await pump(tester, const AssessmentTakeScreen(token: 't1'));

      expect(find.text('Answer honestly.'), findsOneWidget);
      expect(find.text('Start assessment'), findsOneWidget);
      expect(find.text('30 minutes'), findsOneWidget);

      await tester.tap(find.text('Start assessment'));
      await tester.pumpAndSettle();

      expect(find.text('What is 2 + 2?'), findsOneWidget);
      expect(find.text('Question 1 of 2'), findsOneWidget);
      expect(find.text('30:00'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      expect(find.textContaining('Four'), findsOneWidget);
    });

    testWidgets('answering, moving on and submitting', (tester) async {
      await pump(tester, const AssessmentTakeScreen(token: 't1'));
      await tester.tap(find.text('Start assessment'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Four'));
      await tester.pumpAndSettle();
      expect(api.saved, ['1:12']);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Explain depreciation.'), findsOneWidget);
      expect(find.text('Saved earlier'), findsOneWidget, reason: 'the earlier answer is back in the box');

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(find.text('Submit your answers?'), findsOneWidget);
      expect(find.textContaining('You answered 2 of 2'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Submit')));
      await tester.pumpAndSettle();

      expect(api.submits, 1);
      expect(find.text('Assessment submitted'), findsOneWidget);
      expect(find.text('Your score: 80%'), findsOneWidget);
      expect(find.text('You passed'), findsOneWidget);
    });

    testWidgets('while written answers wait for the employer there is no percentage, only the multiple-choice result', (tester) async {
      api.submitResult = const AttemptResult(pendingReview: true, mcqCorrect: 7, mcqTotal: 7);
      await pump(tester, const AssessmentTakeScreen(token: 't1'));
      await tester.tap(find.text('Start assessment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Four'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Submit')));
      await tester.pumpAndSettle();

      expect(find.text('Multiple choice: 7 of 7 correct'), findsOneWidget);
      expect(find.textContaining('marked by the employer'), findsOneWidget);
      expect(find.textContaining('Your score'), findsNothing);
      expect(find.text('You passed'), findsNothing);
    });

    testWidgets('the list says a submitted test is being marked instead of showing a percentage', (tester) async {
      api.invites = [
        AssessmentInvite.fromJson({...inviteJson(token: 'b', status: 'completed'), 'pending_review': true, 'mcq_correct': 7, 'mcq_total': 7}),
      ];
      await pump(tester, const AssessmentsScreen());

      expect(find.text('Being marked'), findsOneWidget);
      expect(find.textContaining('Your score'), findsNothing);
    });

    testWidgets('the instructions are in Swahili', (tester) async {
      await pump(tester, const AssessmentTakeScreen(token: 't1'), locale: const Locale('sw'));
      expect(find.text('Anza jaribio'), findsOneWidget);
      expect(find.text('Dakika 30'), findsOneWidget);
    });
  });
}
