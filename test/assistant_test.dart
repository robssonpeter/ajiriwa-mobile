import 'dart:async';
import 'dart:convert';

import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/features/assistant/data/assistant_api.dart';
import 'package:ajiriwa/features/assistant/domain/assistant_models.dart';
import 'package:ajiriwa/features/assistant/presentation/assistant_cubit.dart';
import 'package:ajiriwa/features/assistant/presentation/assistant_navigation.dart';
import 'package:ajiriwa/features/assistant/presentation/assistant_screen.dart';
import 'package:ajiriwa/features/assistant/presentation/widgets/assistant_cards.dart';
import 'package:ajiriwa/features/assistant/presentation/widgets/assistant_markdown.dart';
import 'package:ajiriwa/features/auth/domain/entities/user.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_event.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_state.dart';
import 'package:ajiriwa/l10n/app_localizations.dart';
import 'package:ajiriwa/l10n/app_localizations_en.dart';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/localized_app.dart';

/// Plays back a scripted server reply for each message sent.
class _FakeApi implements AssistantApi {
  final List<List<AssistantFrame>> replies;
  final sent = <List<AssistantTurn>>[];
  final screens = <AssistantScreenContext?>[];
  final ratings = <(int, bool)>[];
  Object? failWith;

  _FakeApi(this.replies);

  @override
  Stream<AssistantFrame> chat({
    required List<AssistantTurn> history,
    required String language,
    required String sessionId,
    AssistantScreenContext? screen,
    CancelToken? cancelToken,
  }) async* {
    sent.add(history);
    screens.add(screen);
    if (failWith != null) throw failWith!;
    for (final f in replies.removeAt(0)) {
      yield f;
    }
  }

  @override
  Future<void> feedback(int eventId, bool helpful) async => ratings.add((eventId, helpful));
}

class _FakeAuth extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuth(int id) : super(Authenticated(User(id: id, name: 'Asha Juma', email: 'a@example.com', token: 't')));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoNetwork implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _jobs = JobsCard([
  AssistantJob(id: 7, slug: 'accountant-at-crdb', title: 'Accountant', company: 'CRDB', location: 'Dar es Salaam'),
]);

void main() {
  group('the stream', () {
    test('reads NDJSON lines into frames, skipping pings and broken lines', () async {
      final lines = [
        '{"event_id": 12}',
        '{"ping": 1, "t": 1}',
        '{"status": {"tool": "search_jobs"}}',
        '{"card": {"type": "jobs", "jobs": [{"id": 7, "slug": "a", "title": "Accountant"}, {"title": "no slug"}]}}',
        'not json',
        '{"text": "Here are "}',
        '{"text": "two jobs."}',
        '{"done": true, "reply": {"text": "Here are two jobs.", "follow_up": ["Show more"], '
            '"options": [{"label": "Yes", "value": "confirm_apply"}], "navigate": {"route": "/my-resume", "title": "My CV"}}}',
      ];
      // Split mid-line, as the network does.
      final bytes = utf8.encode('${lines.join('\n')}\n');
      final frames = await framesFrom(Stream.fromIterable([bytes.sublist(0, 30), bytes.sublist(30)])).toList();

      expect(frames.map((f) => f.runtimeType).toList(),
          [EventFrame, ToolFrame, CardFrame, TextFrame, TextFrame, DoneFrame]);
      final card = (frames[2] as CardFrame).card as JobsCard;
      expect(card.jobs.single.slug, 'a', reason: 'a job without a slug cannot be opened, so it is left out');
      final reply = (frames.last as DoneFrame).reply!;
      expect(reply.followUp, ['Show more']);
      expect(reply.options.single.value, 'confirm_apply');
      expect(reply.link!.route, '/my-resume');
    });

    test('chip data still arriving is never shown', () {
      expect(visibleWhileStreaming('Here you go.\n\n```json\n{"follow'), 'Here you go.');
      expect(visibleWhileStreaming('Pick one: {"options": [{"lab'), 'Pick one:');
      expect(visibleWhileStreaming('Plain {text} stays'), 'Plain {text} stays');
    });
  });

  group('screens', () {
    test('website paths the assistant uses open the matching app screens', () {
      expect((destinationFor('/browse/jobs?job=nurse-at-x') as PushScreen).location, '/job/nurse-at-x');
      expect((destinationFor('/apply/nurse-at-x') as PushScreen).location, '/job/nurse-at-x');
      expect((destinationFor('/my-applications') as GoToTab).location, AppRouter.applicationsPath);
      expect((destinationFor('/save-jobs') as GoToTab).location, AppRouter.savedJobsPath);
      expect((destinationFor('/my-resume') as PushScreen).location, AppRouter.resumeViewPath);
      expect((destinationFor('/my-resume/edit') as PushScreen).location, AppRouter.resumeEditPath);
      expect(destinationFor('/subscription/select'), isA<OpenPlans>());
      expect(destinationFor('/company/post-job'), isNull, reason: 'not in the app');
    });

    test('the assistant is told the screen it was opened from, as the website page', () {
      final job = screenContextFor('/job/nurse-at-x');
      expect(job.path, '/browse/jobs?job=nurse-at-x');
      expect(job.data, {'job_slug': 'nurse-at-x'});
      expect(screenContextFor('/applications').path, '/my-applications');
      expect(screenContextFor('/resume/edit/experience').path, '/my-resume/edit');
      expect(screenContextFor('/somewhere-else').path, '/dashboard');
    });

    test('a running tool reads as what it is doing', () {
      final l10n = AppLocalizationsEn();
      expect(toolStatusLabel(l10n, null), l10n.assistantThinking);
      expect(toolStatusLabel(l10n, 'search_jobs'), l10n.assistantToolJobs);
      expect(toolStatusLabel(l10n, 'add_cv_experience'), l10n.assistantToolCvWrite);
      expect(toolStatusLabel(l10n, 'generate_cover_letter'), l10n.assistantToolCoverLetter);
      expect(toolStatusLabel(l10n, 'something_new'), l10n.assistantToolGeneric);
    });
  });

  group('in the app\'s language', () {
    test('application states are translated: draft, the employer\'s reply, then the pipeline', () {
      final sw = lookupAppLocalizations(const Locale('sw'));
      expect(applicationStateText(sw, const AssistantApplication(isDraft: true, outcome: 'pending')), sw.assistantDraft);
      expect(applicationStateText(sw, const AssistantApplication(outcome: 'pending', outcomeLabel: 'Awaiting response')),
          'Inasubiri majibu');
      expect(applicationStateText(sw, const AssistantApplication(outcome: 'interview')), sw.replyInterview);
      expect(applicationStateText(sw, const AssistantApplication(status: 'Shortlisted')), sw.statusShortlisted);
      expect(applicationStateText(sw, const AssistantApplication(outcome: 'new_kind', outcomeLabel: 'Something new')),
          'Something new');
    });

    test('a tool the app does not know yet is guessed from its name', () {
      final l10n = AppLocalizationsEn();
      expect(toolStatusLabel(l10n, 'get_subscription_plan'), l10n.assistantToolPlan);
      expect(toolStatusLabel(l10n, 'get_cv_summary'), l10n.assistantToolCvRead);
      expect(toolStatusLabel(l10n, 'compare_job_offers'), l10n.assistantToolJobs);
    });
  });

  group('the conversation', () {
    test('a reply streams in, tool-step text is dropped, cards and chips are kept', () async {
      final api = _FakeApi([
        [
          const EventFrame(3),
          const TextFrame('Let me look.'),
          const ResetFrame(),
          const ToolFrame('search_jobs'),
          const CardFrame(_jobs),
          const TextFrame('I found one job.'),
          const DoneFrame(ReplyParts(text: 'I found one job.', followUp: ['Save it'])),
        ],
      ]);
      final cubit = AssistantCubit(api: api, language: () => 'sw');
      await cubit.send('Find accountant jobs', screen: const AssistantScreenContext(path: '/browse/jobs'));

      final reply = cubit.state.entries.last;
      expect(cubit.state.busy, isFalse);
      expect(reply.text, 'I found one job.');
      expect(reply.cards.single, isA<JobsCard>());
      expect(reply.followUp, ['Save it']);
      expect(reply.eventId, 3);
      expect(api.screens.single!.path, '/browse/jobs');

      await cubit.rate(1, true);
      expect(api.ratings, [(3, true)]);
      expect(cubit.state.entries.last.helpful, isTrue);
    });

    test('the next message carries the conversation as text', () async {
      final api = _FakeApi([
        [const DoneFrame(ReplyParts(text: 'Hello Asha.'))],
        [const DoneFrame(ReplyParts(text: 'Done.'))],
      ]);
      final cubit = AssistantCubit(api: api, language: () => 'en');
      await cubit.send('Hi');
      await cubit.send('Add Excel to my skills');

      expect(api.sent.last.map((t) => '${t.role}:${t.content}').toList(),
          ['user:Hi', 'assistant:Hello Asha.', 'user:Add Excel to my skills']);
    });

    test('a failure says so and the question can be asked again', () async {
      final api = _FakeApi([
        [const DoneFrame(ReplyParts(text: 'Here you go.'))],
      ])
        ..failWith = DioException(
          requestOptions: RequestOptions(),
          response: Response(requestOptions: RequestOptions(), statusCode: 429),
          type: DioExceptionType.badResponse,
        );
      final cubit = AssistantCubit(api: api, language: () => 'en');
      await cubit.send('Find jobs');
      expect(cubit.state.error, AssistantError.busy);
      expect(cubit.state.entries.single.fromUser, isTrue, reason: 'no empty reply bubble is left behind');

      api.failWith = null;
      await cubit.retry();
      expect(cubit.state.error, isNull);
      expect(cubit.state.entries.map((e) => e.text).toList(), ['Find jobs', 'Here you go.']);
    });

    test('another signed-in user starts a fresh conversation', () async {
      final api = _FakeApi([
        [const DoneFrame(ReplyParts(text: 'Hi.'))],
      ]);
      final cubit = AssistantCubit(api: api, language: () => 'en')..ensureOwner(1);
      await cubit.send('Hello');
      cubit.ensureOwner(1);
      expect(cubit.state.entries, hasLength(2));
      cubit.ensureOwner(2);
      expect(cubit.state.entries, isEmpty);
    });
  });

  group('text', () {
    test('lists, headings and paragraphs are told apart', () {
      final blocks = parseBlocks('## Your CV\nIt looks good.\nTwo things:\n- Add **Excel**\n2. Fix dates\n\nDone.');
      expect(blocks.map((b) => (b.text, b.marker, b.heading)).toList(), [
        ('Your CV', null, true),
        ('It looks good. Two things:', null, false),
        ('Add **Excel**', '•', false),
        ('Fix dates', '2.', false),
        ('Done.', null, false),
      ]);
    });

    test('a cover letter copies as plain paragraphs', () {
      expect(htmlToPlainText('<p>Dear Sir,</p><p>I am applying &amp; ready.<br>Thanks</p>'),
          'Dear Sir,\n\nI am applying & ready.\nThanks');
    });
  });

  group('the screen', () {
    late _FakeApi api;

    setUp(() async {
      await di.sl.reset();
      api = _FakeApi([]);
      di.sl.registerSingleton<AssistantCubit>(AssistantCubit(api: api, language: () => 'en'));
      di.sl.registerSingleton<AppConfig>(AppConfig(apiClient: _NoNetwork())..apply({'mode': 'in_app'}));
    });

    Future<void> open(WidgetTester tester, {String? jobTitle}) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => AssistantScreen(
            screen: const AssistantScreenContext(path: '/browse/jobs?job=accountant-at-crdb'),
            jobTitle: jobTitle,
          ),
        ),
        GoRoute(path: AppRouter.jobViewPath, builder: (_, s) => Text('JOB ${s.pathParameters['slug']}')),
      ]);
      await tester.pumpWidget(BlocProvider<AuthBloc>.value(
        value: _FakeAuth(1),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: testLocalizationsDelegates,
          supportedLocales: testSupportedLocales,
          locale: const Locale('en'),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('greets by first name and offers questions about the job it was opened from', (tester) async {
      await open(tester, jobTitle: 'Accountant');
      expect(find.text("Hi Asha, I'm Ari. How can I help?"), findsOneWidget);
      expect(find.text('Am I a good fit for this job?'), findsOneWidget);
    });

    testWidgets('a reply shows its job cards and chips; a job opens its screen', (tester) async {
      api.replies.add([
        const CardFrame(_jobs),
        const DoneFrame(ReplyParts(text: 'One **good** match.', followUp: ['Show more'])),
      ]);
      await open(tester);
      await tester.tap(find.text('Find jobs that fit my CV'));
      await tester.pumpAndSettle();

      expect(api.screens.single!.path, '/browse/jobs?job=accountant-at-crdb');
      expect(find.text('Accountant'), findsOneWidget);
      expect(find.text('CRDB · Dar es Salaam'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Show more'), findsOneWidget);

      await tester.tap(find.text('Accountant'));
      await tester.pumpAndSettle();
      expect(find.text('JOB accountant-at-crdb'), findsOneWidget);
    });

    testWidgets('a long reply scrolls itself into view as it arrives', (tester) async {
      final long = [for (var i = 0; i < 60; i++) 'Line $i of the answer.'].join('\n\n');
      api.replies.add([
        TextFrame('$long\n\n'),
        const TextFrame('LAST LINE'),
        DoneFrame(ReplyParts(text: '$long\n\nLAST LINE', followUp: const ['More'])),
      ]);
      await open(tester);
      await tester.tap(find.text('Find jobs that fit my CV'));
      await tester.pumpAndSettle();

      final last = tester.getRect(find.text('LAST LINE'));
      final list = tester.getRect(find.byType(ListView).first);
      expect(last.bottom, lessThanOrEqualTo(list.bottom), reason: 'the end of the reply is on screen');
      expect(last.top, greaterThanOrEqualTo(list.top));
    });

    testWidgets('opened on an analysis fix, the agreed text comes back with Use this', (tester) async {
      api.replies.add([
        const DoneFrame(ReplyParts(text: 'Here is the final version.', fixText: 'Sold software to 40 shops.')),
      ]);
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      String? returned;
      await tester.pumpWidget(BlocProvider<AuthBloc>.value(
        value: _FakeAuth(1),
        child: MaterialApp(
          localizationsDelegates: testLocalizationsDelegates,
          supportedLocales: testSupportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => returned = await Navigator.of(context).push<String>(MaterialPageRoute(
                  builder: (_) => const AssistantScreen(
                    screen: AssistantScreenContext(path: '/browse/jobs?job=x'),
                    firstMessage: 'Help me with this fix',
                    fixTitle: 'Connect your skills to sales',
                  ),
                )),
                child: const Text('OPEN'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();

      expect(find.text('Ready for: Connect your skills to sales'), findsOneWidget);
      expect(find.text('Sold software to 40 shops.'), findsOneWidget);
      await tester.tap(find.text('Use this'));
      await tester.pumpAndSettle();
      expect(returned, 'Sold software to 40 shops.');
    });

    testWidgets('a feature that needs a plan offers the plans', (tester) async {
      api.replies.add([const CardFrame(UpgradeCard()), const DoneFrame(ReplyParts(text: ''))]);
      await open(tester);
      await tester.enterText(find.byType(TextField), 'Rewrite my summary');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('This needs a plan'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'View Plans'), findsOneWidget);
    });
  });

  test('suggestions that say the same thing show once', () {
    final chips = distinctChips([
      ('Write cover letter', 'a'),
      ('Apply now', 'b'),
      ('Write a cover letter for me', 'c'),
      ('Optimize my CV', 'd'),
    ]);
    expect(chips.map((c) => c.$1), ['Write cover letter', 'Apply now', 'Optimize my CV']);
  });
}
