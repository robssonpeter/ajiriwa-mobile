import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:ajiriwa/features/interviews/data/interviews_api.dart';
import 'package:ajiriwa/features/interviews/domain/interview.dart';
import 'package:ajiriwa/features/interviews/domain/interview_invite.dart';
import 'package:ajiriwa/features/interviews/presentation/interviews_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

Map<String, dynamic> scheduled({
  Object id = 1,
  String date = '2026-12-24',
  String? time = '10:30:00',
  int type = 3,
  String? link = 'https://meet.example.com/abc',
  bool done = false,
  int applicationId = 10,
  String title = 'Accountant',
  Map<String, dynamic>? prep,
  String? confirmed,
  String? declined,
}) =>
    {
      'id': id,
      'source': 'scheduled',
      'date': date,
      'time': time,
      'formatted_date': '24th December 2026',
      'interview_type': type,
      'type_label': 'Virtual',
      'venue': null,
      'meeting_link': link,
      'notes': 'Bring your ID',
      'done': done,
      'job_title': title,
      'company_name': 'Acme Ltd',
      'company_logo': null,
      'application_id': applicationId,
      'job_slug': 'accountant',
      'prep_tips': prep,
      'interview_confirmed_at': confirmed,
      'interview_declined_at': declined,
    };

Map<String, dynamic> pending({int applicationId = 20, bool selfReported = false}) => {
      'id': 'app-$applicationId',
      'source': 'pending_details',
      'self_reported': selfReported,
      'date': null,
      'time': null,
      'formatted_date': null,
      'interview_type': null,
      'type_label': 'Interview',
      'done': false,
      'job_title': 'Driver',
      'company_name': 'Moving Co',
      'application_id': applicationId,
      'interview_confirmed_at': null,
    };

Interview parse(Map<String, dynamic> json) => Interview.fromJson(json);

InterviewInvite invite({String token = 'tok1', List<Map<String, dynamic>>? slots}) => InterviewInvite.fromJson({
      'token': token,
      'application_id': 30,
      'job_title': 'Driver',
      'company_name': 'Moving Co',
      'company_logo': null,
      'notes': 'Bring your licence',
      'expires_at': '2099-12-30 17:00:00',
      'slots': slots ??
          [
            {'index': 0, 'date': '2099-12-28', 'time': '14:00', 'interview_type': 1, 'type_label': 'Face to Face', 'venue': 'Masaki office', 'meeting_link': null},
            {'index': 1, 'date': '2099-12-28', 'time': '9:30 AM', 'interview_type': 3, 'type_label': 'Virtual', 'venue': null, 'meeting_link': 'https://meet.example.com/x'},
          ],
    });

class FakeApi implements InterviewsApi {
  List<Interview> interviews;
  final confirmed = <int>[];
  bool failConfirm = false;
  int prepCalls = 0;

  FakeApi(this.interviews);

  @override
  Future<List<Interview>> load() async => interviews;

  List<InterviewInvite> offered = [];
  final booked = <String>[];
  String? bookFailsWith;

  @override
  Future<List<InterviewInvite>> invites() async => offered;

  @override
  Future<void> book(String token, int slotIndex) async {
    if (bookFailsWith != null) throw Exception(bookFailsWith);
    booked.add('$token:$slotIndex');
    // the server turns the invite into a scheduled interview
    offered = offered.where((i) => i.token != token).toList();
  }

  final declined = <String>[];
  bool failDecline = false;

  @override
  Future<void> decline(int applicationId, {String? reason}) async {
    if (failDecline) throw Exception('Could not reach the server.');
    declined.add('$applicationId:${reason ?? ''}');
  }

  @override
  Future<void> confirm(int applicationId) async {
    if (failConfirm) throw Exception('Could not confirm. Please try again.');
    confirmed.add(applicationId);
  }

  @override
  Future<InterviewPrep> prep(String interviewId, {bool refresh = false}) async {
    prepCalls++;
    return const InterviewPrep(tips: ['Arrive early'], likelyQuestions: ['Tell me about yourself'], questionsToAsk: ['What does success look like?']);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Interview.fromJson', () {
    test('combines the date and time', () {
      final interview = parse(scheduled());
      expect(interview.startsAt, DateTime(2026, 12, 24, 10, 30));
      expect(interview.source, InterviewSource.scheduled);
      expect(interview.canPrepare, isTrue);
    });

    test('a date without a time is the start of that day', () {
      final interview = parse(scheduled(time: null));
      expect(interview.startsAt, DateTime(2026, 12, 24));
      expect(interview.hasTime, isFalse);
    });

    test('an invitation with no date has no start and cannot be prepared for', () {
      final interview = parse(pending());
      expect(interview.startsAt, isNull);
      expect(interview.source, InterviewSource.pendingDetails);
      expect(interview.canPrepare, isFalse);
    });

    test('empty prep from the server counts as none', () {
      expect(parse(scheduled(prep: {'tips': []})).prep, isNull);
      expect(parse(scheduled(prep: {'tips': ['Be early']})).prep!.tips, ['Be early']);
    });

    test('reads the confirmation', () {
      expect(parse(scheduled(confirmed: '2026-12-20 09:00:00')).confirmed, isTrue);
      expect(parse(scheduled()).confirmed, isFalse);
    });
  });

  group('InterviewGroups', () {
    final now = DateTime(2026, 12, 24, 12, 0);

    test('splits upcoming, waiting and past, in the right order', () {
      final groups = InterviewGroups.of([
        parse(scheduled(id: 1, date: '2026-12-30')),
        parse(scheduled(id: 2, date: '2026-12-25')),
        parse(scheduled(id: 3, date: '2026-12-01')),
        parse(scheduled(id: 4, date: '2026-12-10')),
        parse(scheduled(id: 5, date: '2026-12-26', done: true)),
        parse(pending()),
      ], now: now);

      expect(groups.upcoming.map((i) => i.id), ['2', '1']);
      expect(groups.awaitingDetails.map((i) => i.applicationId), [20]);
      // most recent date first; the one marked done sits by its date
      expect(groups.past.map((i) => i.id), ['5', '4', '3']);
    });

    test('an interview stays upcoming for two hours after it starts', () {
      final groups = InterviewGroups.of([parse(scheduled(date: '2026-12-24', time: '11:00'))], now: now);
      expect(groups.upcoming, hasLength(1));

      final later = InterviewGroups.of([parse(scheduled(date: '2026-12-24', time: '11:00'))], now: DateTime(2026, 12, 24, 13, 30));
      expect(later.past, hasLength(1));
    });

    test('daysUntil counts calendar days', () {
      expect(daysUntil(DateTime(2026, 12, 24, 23, 0), now: DateTime(2026, 12, 24, 0, 5)), 0);
      expect(daysUntil(DateTime(2026, 12, 25, 8, 0), now: DateTime(2026, 12, 24, 22, 0)), 1);
      expect(daysUntil(DateTime(2026, 12, 20), now: DateTime(2026, 12, 24)), -4);
    });
  });

  test('My Interviews keeps the Profile tab lit, since that is where it is opened from', () {
    expect(AppRouter.getTabIndex(AppRouter.interviewsPath), AppRouter.profileTabIndex);
  });

  group('screen', () {
    late FakeApi api;

    setUp(() async {
      await di.sl.reset();
    });

    Future<void> open(WidgetTester tester, List<Map<String, dynamic>> items, {Locale locale = const Locale('en')}) async {
      api = FakeApi(items.map(parse).toList());
      di.sl.registerSingleton<InterviewsApi>(api);
      await tester.binding.setSurfaceSize(const Size(420, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(localizedApp(const InterviewsScreen(), locale: locale));
      await tester.pumpAndSettle();
    }

    final soon = DateTime.now().add(const Duration(days: 3));
    String ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    testWidgets('empty state explains itself', (tester) async {
      await open(tester, []);
      expect(find.text('No interviews yet'), findsOneWidget);
    });

    testWidgets('lists an upcoming interview with a countdown and its actions', (tester) async {
      await open(tester, [scheduled(date: ymd(soon))]);

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Accountant'), findsOneWidget);
      expect(find.text('In 3 days'), findsOneWidget);
      expect(find.text("Confirm I'll attend"), findsOneWidget);
      expect(find.text('Prepare'), findsOneWidget);
      expect(find.text('Join meeting'), findsOneWidget);
    });

    testWidgets('confirming attendance asks the server and swaps the button for the confirmation', (tester) async {
      await open(tester, [scheduled(date: ymd(soon))]);

      await tester.tap(find.text("Confirm I'll attend"));
      await tester.pumpAndSettle();

      expect(api.confirmed, [10]);
      expect(find.text("You've confirmed you'll attend"), findsOneWidget);
      expect(find.text("Confirm I'll attend"), findsNothing);
    });

    testWidgets('a failed confirmation says why and keeps the button', (tester) async {
      await open(tester, [scheduled(date: ymd(soon))]);
      api.failConfirm = true;

      await tester.tap(find.text("Confirm I'll attend"));
      await tester.pumpAndSettle();

      expect(find.text('Could not confirm. Please try again.'), findsOneWidget);
      expect(find.text("Confirm I'll attend"), findsOneWidget);
    });

    testWidgets('Prepare makes tips and shows all three lists', (tester) async {
      await open(tester, [scheduled(date: ymd(soon))]);

      await tester.tap(find.text('Prepare'));
      await tester.pumpAndSettle();

      expect(api.prepCalls, 1);
      expect(find.text('Prepare for your interview'), findsOneWidget);
      expect(find.text('Arrive early'), findsOneWidget);
      expect(find.text('Tell me about yourself'), findsOneWidget);
      expect(find.text('What does success look like?'), findsOneWidget);
    });

    testWidgets('tips already on the interview open without asking the server again', (tester) async {
      await open(tester, [
        scheduled(date: ymd(soon), prep: {'tips': ['Saved tip']}),
      ]);

      await tester.tap(find.text('Prepare'));
      await tester.pumpAndSettle();

      expect(api.prepCalls, 0);
      expect(find.text('Saved tip'), findsOneWidget);
    });

    testWidgets('an invitation with no date waits for details, with nothing to confirm or prepare', (tester) async {
      await open(tester, [pending()]);

      expect(find.text('Waiting for details'), findsOneWidget);
      expect(find.text('Invited. The employer hasn\'t sent a date yet.'), findsOneWidget);
      expect(find.text("Confirm I'll attend"), findsNothing);
      expect(find.text('Prepare'), findsNothing);
    });

    testWidgets('a self-reported invitation is not worded as one Ajiriwa holds', (tester) async {
      await open(tester, [pending(selfReported: true)]);
      expect(find.textContaining('You told us you were invited'), findsOneWidget);
    });

    testWidgets('past interviews have no confirm or prepare', (tester) async {
      await open(tester, [scheduled(date: '2026-01-05')]);

      expect(find.text('Past'), findsOneWidget);
      expect(find.text("Confirm I'll attend"), findsNothing);
      expect(find.text('Prepare'), findsNothing);
    });

    testWidgets('the date is written in the app language, not the server\'s English', (tester) async {
      await open(tester, [scheduled(date: '2026-12-24')], locale: const Locale('sw'));

      expect(find.textContaining('Desemba'), findsOneWidget);
      expect(find.textContaining('December'), findsNothing);
    });

    group('times an employer offered', () {
      testWidgets('are shown first, even when there is no interview yet', (tester) async {
        api = FakeApi([])..offered = [invite()];
        di.sl.registerSingleton<InterviewsApi>(api);
        await tester.binding.setSurfaceSize(const Size(420, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(localizedApp(const InterviewsScreen()));
        await tester.pumpAndSettle();

        expect(find.text('No interviews yet'), findsNothing, reason: 'an invitation is something to act on');
        expect(find.text('Choose a time'), findsNWidgets(2), reason: 'the section heading and the button');
        expect(find.text('Driver'), findsOneWidget);
        expect(find.text('Bring your licence'), findsOneWidget);
        expect(find.textContaining('Choose before'), findsOneWidget);
      });

      testWidgets('the picker lists the times earliest first, with where, and books only after one is chosen', (tester) async {
        api = FakeApi([])..offered = [invite()];
        di.sl.registerSingleton<InterviewsApi>(api);
        await tester.binding.setSurfaceSize(const Size(420, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(localizedApp(const InterviewsScreen()));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilledButton, 'Choose a time'));
        await tester.pumpAndSettle();

        expect(find.text('Choose a time for your interview'), findsOneWidget);
        expect(find.text('Masaki office'), findsOneWidget);
        expect(find.text('https://meet.example.com/x'), findsOneWidget);
        // 9:30 AM (index 1) sorts before 14:00 (index 0)
        final first = tester.getTopLeft(find.textContaining('9:30')).dy;
        final second = tester.getTopLeft(find.textContaining('2:00')).dy;
        expect(first, lessThan(second));

        // Nothing chosen yet: the button does nothing
        final book = find.widgetWithText(FilledButton, 'Book this time');
        expect(tester.widget<FilledButton>(book).onPressed, isNull);

        await tester.tap(find.textContaining('9:30'));
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(book).onPressed, isNotNull);

        await tester.tap(book);
        await tester.pumpAndSettle();

        expect(api.booked, ['tok1:1'], reason: 'the chosen time\'s own index goes to the server');
        expect(find.text('Your interview is booked.'), findsOneWidget);
        expect(find.text('Choose a time'), findsNothing, reason: 'the invitation is gone once answered');
      });

      testWidgets('a time that is no longer available says so, and the stale invitation disappears', (tester) async {
        api = FakeApi([])
          ..offered = [invite()]
          ..bookFailsWith = 'This invitation has already been answered.';
        di.sl.registerSingleton<InterviewsApi>(api);
        await tester.binding.setSurfaceSize(const Size(420, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(localizedApp(const InterviewsScreen()));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Choose a time'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('2:00'));
        await tester.pumpAndSettle();

        // The server has meanwhile answered it (another device): its list no longer has it
        api.offered = [];
        await tester.tap(find.widgetWithText(FilledButton, 'Book this time'));
        await tester.pumpAndSettle();

        expect(find.text('Your interview is booked.'), findsNothing);
        expect(find.text('Choose a time'), findsNothing);
      });

      group("I can't attend", () {
      Future<void> openDecline(WidgetTester tester, Map<String, dynamic> item) async {
        await open(tester, [item]);
        await tester.ensureVisible(find.text("I can't attend"));
        await tester.tap(find.text("I can't attend"));
        await tester.pumpAndSettle();
      }

      testWidgets('is offered on an interview still ahead, and asks first, naming the employer', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon)));

        expect(find.text("Can't make this interview?"), findsOneWidget);
        expect(find.textContaining('We will tell Acme Ltd'), findsOneWidget);
        expect(api.declined, isEmpty, reason: 'nothing is sent until it is confirmed in the dialog');
      });

      testWidgets('cancelling the dialog sends nothing', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon)));

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(api.declined, isEmpty);
        expect(find.text("You told the employer you can't attend"), findsNothing);
      });

      testWidgets('tells the employer, with the reason, and the card says so', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon)));

        await tester.enterText(find.byType(TextField), 'I have a clash that day');
        await tester.tap(find.text('Tell the employer'));
        await tester.pumpAndSettle();

        expect(api.declined, ['10:I have a clash that day']);
        expect(find.text("You told the employer you can't attend"), findsOneWidget);
        expect(find.text('The employer has been told you can\'t attend.'), findsOneWidget);
        expect(find.text("I can't attend"), findsNothing, reason: 'already said');
      });

      testWidgets('a reason is optional', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon)));

        await tester.tap(find.text('Tell the employer'));
        await tester.pumpAndSettle();

        expect(api.declined, ['10:']);
      });

      testWidgets('works after confirming: it cancels the confirmation', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon), confirmed: '2026-12-20 09:00:00'));
        expect(find.text("You've confirmed you'll attend"), findsOneWidget);

        await tester.tap(find.text('Tell the employer'));
        await tester.pumpAndSettle();

        expect(find.text("You've confirmed you'll attend"), findsNothing);
        expect(find.text("You told the employer you can't attend"), findsOneWidget);
      });

      testWidgets('confirming after all undoes it', (tester) async {
        await openDecline(tester, scheduled(date: ymd(soon)));
        await tester.tap(find.text('Tell the employer'));
        await tester.pumpAndSettle();
        expect(find.text("You told the employer you can't attend"), findsOneWidget);

        await tester.tap(find.text("Confirm I'll attend"));
        await tester.pumpAndSettle();

        expect(find.text("You told the employer you can't attend"), findsNothing);
        expect(find.text("You've confirmed you'll attend"), findsOneWidget);
        expect(find.text("I can't attend"), findsOneWidget);
      });

      testWidgets('a failure keeps the card as it was and says why', (tester) async {
        await open(tester, [scheduled(date: ymd(soon))]);
        api.failDecline = true;
        await tester.ensureVisible(find.text("I can't attend"));
        await tester.tap(find.text("I can't attend"));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tell the employer'));
        await tester.pumpAndSettle();

        expect(find.text('Could not reach the server.'), findsOneWidget);
        expect(find.text("You told the employer you can't attend"), findsNothing);
        expect(find.text("I can't attend"), findsOneWidget, reason: 'it can be tried again');
      });

      testWidgets('an interview the server already knows is declined shows as declined', (tester) async {
        await open(tester, [scheduled(date: ymd(soon), declined: '2026-12-21 10:00:00')]);

        expect(find.text("You told the employer you can't attend"), findsOneWidget);
        expect(find.text("I can't attend"), findsNothing);
      });

      testWidgets('is not offered for a past interview, or one with no date yet', (tester) async {
        await open(tester, [scheduled(date: '2026-01-05'), pending()]);

        expect(find.text("I can't attend"), findsNothing);
      });

      testWidgets('speaks Swahili', (tester) async {
        await open(tester, [scheduled(date: ymd(soon))], locale: const Locale('sw'));

        expect(find.text('Siwezi kuhudhuria'), findsOneWidget);
        await tester.ensureVisible(find.text('Siwezi kuhudhuria'));
        await tester.tap(find.text('Siwezi kuhudhuria'));
        await tester.pumpAndSettle();
        expect(find.text('Huwezi kuhudhuria usaili huu?'), findsOneWidget);
        expect(find.text('Mwambie mwajiri'), findsOneWidget);
      });
    });

    testWidgets('speaks Swahili', (tester) async {
        api = FakeApi([])..offered = [invite()];
        di.sl.registerSingleton<InterviewsApi>(api);
        await tester.binding.setSurfaceSize(const Size(420, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(localizedApp(const InterviewsScreen(), locale: const Locale('sw')));
        await tester.pumpAndSettle();

        expect(find.text('Chagua wakati'), findsWidgets);
        expect(find.textContaining('Chagua kabla ya'), findsOneWidget);
      });
    });

    testWidgets('speaks Swahili', (tester) async {
      await open(tester, [scheduled(date: ymd(soon))], locale: const Locale('sw'));

      expect(find.text('Unaokuja'), findsOneWidget);
      expect(find.text('Baada ya siku 3'), findsOneWidget);
      expect(find.text('Thibitisha nitahudhuria'), findsOneWidget);
      expect(find.text('Jiandae'), findsOneWidget);
    });
  });
}
