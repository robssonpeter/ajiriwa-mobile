import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/core/network/api_client.dart';
import 'package:ajiriwa/core/platform/screen_security.dart';
import 'package:ajiriwa/features/auth/domain/entities/user.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_event.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_state.dart';
import 'package:ajiriwa/features/cv_assistant/data/cv_assistant_api.dart';
import 'package:ajiriwa/features/cv_assistant/domain/cv_draft.dart';
import 'package:ajiriwa/features/cv_assistant/presentation/cv_assistant_screen.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ajiriwa/core/navigation/app_router.dart';

import 'helpers/localized_app.dart';

class _FakeAuth extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuth()
      : super(const Authenticated(User(id: 1, name: 'Asha Juma Hassan', email: 'asha@example.com', token: 't', selectedCandidateId: 9)));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeApi implements CvAssistantApi {
  CvDraft? sent;
  List<String> questions = [];
  bool draft = false;
  PersonalPrefill? prefillResult = const PersonalPrefill(phone: '0712345678', address: 'Dar es Salaam');

  @override
  Future<PersonalPrefill?> prefill() async => prefillResult;

  @override
  Future<CvBuildResult> build(int candidateId, CvDraft d,
      {Map<String, String> answers = const {}, int round = 0, bool stopQuestions = false}) async {
    sent = d;
    return CvBuildResult.fromJson({
      'data': {
        'personal': {'first_name': 'Asha', 'last_name': 'Hassan', 'professional_title': 'Accountant'},
        'career_objective': 'A careful accountant.',
        'experiences': [
          {'title': 'Clerk', 'company': 'Acme', 'description': 'Kept the books.'}
        ],
        'skills': [
          {'name': 'Excel'}
        ],
      },
      'clarifications': round == 0 ? questions : [],
      'clarification_count': round,
    });
  }

  @override
  Future<CvSaveResult> save(int candidateId, WrittenCv cv) async => CvSaveResult(isDraft: draft);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoNetwork implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

AppConfig _payments(String mode, {bool store = false}) =>
    AppConfig(apiClient: _NoNetwork(), storeBuild: store)..apply({'mode': mode});

void main() {
  late _FakeApi api;

  setUp(() async {
    ScreenSecurity.resetForTest();
    await di.sl.reset();
    api = _FakeApi();
    di.sl.registerSingleton<CvAssistantApi>(api);
    di.sl.registerSingleton<AppConfig>(_payments('in_app'));
  });

  Future<void> open(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => BlocProvider<AuthBloc>.value(value: _FakeAuth(), child: const CvAssistantScreen()),
      ),
      // Stands in for the screen where the saved CV is shown in a template, with a Done button.
      GoRoute(
        path: AppRouter.resumeDesignPath,
        builder: (context, _) => Scaffold(
          body: Center(child: ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('DESIGN DONE'))),
        ),
      ),
    ]);
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      locale: locale,
      localizationsDelegates: testLocalizationsDelegates,
      supportedLocales: testSupportedLocales,
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('starts with the name from the account and what sign-up already collected', (tester) async {
    await open(tester);

    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Juma'), findsOneWidget, reason: 'the middle name');
    expect(find.text('Hassan'), findsOneWidget, reason: 'the last name is the last word');
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.text('0712345678'), findsOneWidget, reason: 'the phone number given at sign-up');
    expect(find.text('Dar es Salaam'), findsOneWidget);
  });

  testWidgets('will not go on without a name', (tester) async {
    await open(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'First name'), '');
    await tapText(tester, 'Next');

    expect(find.text('Please add your first and last name.'), findsOneWidget);
    expect(find.text('Tell us about yourself'), findsNothing);
  });

  testWidgets('the second step is the person describing themselves, with ideas to start from', (tester) async {
    await open(tester);
    await tapText(tester, 'Next');

    expect(find.text('Tell us about yourself'), findsOneWidget);
    expect(find.text('You could talk about:'), findsOneWidget);
    expect(find.textContaining('What you are good at'), findsOneWidget);
    expect(find.textContaining('Swahili or English'), findsOneWidget);
  });

  testWidgets('will not write a CV with nothing to write about', (tester) async {
    await open(tester);
    for (var i = 0; i < 6; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'Write my CV');

    expect(find.text('Tell us about yourself, or add a job, school or skill, so we have something to write about.'), findsOneWidget);
    expect(api.sent, isNull);
  });

  testWidgets('will not write a CV until its language is chosen', (tester) async {
    await open(tester);
    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'About me'), 'Mimi ni mhasibu.');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'Write my CV');

    expect(find.text('Please choose the language of your CV.'), findsOneWidget);
    expect(api.sent, isNull);
  });

  testWidgets('education asks when it started, so the CV does not invent a year', (tester) async {
    await open(tester);
    for (var i = 0; i < 3; i++) {
      await tapText(tester, 'Next');
    }

    expect(find.text('Year started'), findsOneWidget);
    expect(find.text('Year finished'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Year started'), '2018');
    await tester.enterText(find.widgetWithText(TextFormField, 'School or college'), 'IFM');
    await tapText(tester, 'Next');
    await tapText(tester, 'Back');
    expect(find.text('2018'), findsOneWidget);
  });

  testWidgets('the person writes in Swahili, picks an English CV, and both reach the writer', (tester) async {
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'About me'), 'Mimi ni mhasibu ninayetaka kazi Dar es Salaam.');
    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'Employer'), 'Acme');
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tester.enterText(find.byType(TextField).first, 'Excel');
    await tapText(tester, 'Add');
    expect(find.widgetWithText(InputChip, 'Excel'), findsOneWidget);
    await tapText(tester, 'Next');
    await tapText(tester, 'Add a referee');
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Mr Mushi');
    await tapText(tester, 'Next');
    await tapText(tester, 'English');
    await tapText(tester, 'Write my CV');

    final sent = api.sent!;
    expect(sent.aboutMe, 'Mimi ni mhasibu ninayetaka kazi Dar es Salaam.');
    expect(sent.cvLanguage, 'en');
    expect(sent.experiences.first.company, 'Acme');
    expect(sent.skills, ['Excel']);
    expect(sent.referees.single.name, 'Mr Mushi');
    expect(sent.phone, '0712345678');
    final form = sent.toFormData();
    expect(form['about_me'], contains('mhasibu'));
    expect(form['cv_language'], 'en');
    expect(form['referees'], hasLength(1));

    expect(find.text('Your CV is ready'), findsOneWidget);
    expect(ScreenSecurity.holders, 1, reason: 'the written CV is protected from screenshots while it is on screen');
    await tapText(tester, 'Save and choose a design');
    expect(ScreenSecurity.holders, 0, reason: 'and released when the screen is left');

    // The saved CV opens in a design screen (template and colour); the message comes after it.
    expect(find.text('DESIGN DONE'), findsOneWidget);
    expect(find.text('Your CV is saved to your profile.'), findsNothing);
    await tapText(tester, 'DESIGN DONE');
    expect(find.text('Your CV is saved to your profile.'), findsOneWidget);
  });

  testWidgets('shows the writer\'s questions and then the CV', (tester) async {
    api.questions = ['What did you achieve at Acme?'];
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'About me'), 'Accountant.');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'English');
    await tapText(tester, 'Write my CV');

    expect(find.text('A few quick questions'), findsOneWidget);
    expect(find.text('What did you achieve at Acme?'), findsOneWidget);

    await tapText(tester, 'Skip the questions');

    expect(find.text('Your CV is ready'), findsOneWidget);
  });

  testWidgets('a draft says a plan is needed', (tester) async {
    api.draft = true;
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'About me'), 'Accountant.');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'English');
    await tapText(tester, 'Write my CV');
    await tapText(tester, 'Save and choose a design');
    await tapText(tester, 'DESIGN DONE');

    expect(find.textContaining('saved as a draft'), findsOneWidget);
    expect(find.text('Choose a plan'), findsOneWidget);
  });

  testWidgets('a store build saves the draft without offering a plan', (tester) async {
    await di.sl.unregister<AppConfig>();
    di.sl.registerSingleton<AppConfig>(_payments('in_app', store: true));
    api.draft = true;
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'About me'), 'Accountant.');
    for (var i = 0; i < 5; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'English');
    await tapText(tester, 'Write my CV');
    await tapText(tester, 'Save and choose a design');
    await tapText(tester, 'DESIGN DONE');

    expect(find.text('Your CV is saved to your profile.'), findsOneWidget);
    expect(find.text('Choose a plan'), findsNothing);
  });

  testWidgets('is in Swahili', (tester) async {
    await open(tester, locale: const Locale('sw'));

    expect(find.text('Nitengenezee CV'), findsOneWidget);
    expect(find.textContaining('Taarifa zako'), findsOneWidget);
    expect(find.text('Endelea'), findsOneWidget);

    await tapText(tester, 'Endelea');
    expect(find.text('Tuambie kuhusu wewe'), findsOneWidget);
  });
}
