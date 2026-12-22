import 'package:ajiriwa/core/di/injection_container.dart' as di;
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

  @override
  Future<CvBuildResult> build(int candidateId, CvDraft d,
      {Map<String, String> answers = const {}, int round = 0, bool stopQuestions = false}) async {
    sent = d;
    return CvBuildResult.fromJson({
      'data': {
        'personal': {'first_name': 'Asha', 'last_name': 'Juma Hassan', 'professional_title': 'Accountant'},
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

void main() {
  late _FakeApi api;

  setUp(() async {
    await di.sl.reset();
    api = _FakeApi();
    di.sl.registerSingleton<CvAssistantApi>(api);
  });

  Future<void> open(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(localizedApp(
      BlocProvider<AuthBloc>.value(value: _FakeAuth(), child: const CvAssistantScreen()),
      locale: locale,
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('starts with the name from the account', (tester) async {
    await open(tester);

    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Hassan'), findsOneWidget, reason: 'the last name is the last word; Juma is the middle name');
    expect(find.text('asha@example.com'), findsOneWidget);
  });

  testWidgets('will not go on without a name', (tester) async {
    await open(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'First name'), '');
    await tapText(tester, 'Next');

    expect(find.text('Please add your first and last name.'), findsOneWidget);
    expect(find.text('Add a job'), findsNothing);
  });

  testWidgets('will not write a CV with nothing to write about', (tester) async {
    await open(tester);
    for (var i = 0; i < 3; i++) {
      await tapText(tester, 'Next');
    }
    await tapText(tester, 'Write my CV');

    expect(find.text('Add at least one job, school or skill so we have something to write about.'), findsOneWidget);
    expect(api.sent, isNull);
  });

  testWidgets('fills the four steps, writes the CV, shows it and saves it', (tester) async {
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'Employer'), 'Acme');
    await tester.enterText(find.widgetWithText(TextFormField, 'Your job title'), 'Clerk');
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tester.enterText(find.byType(TextField).first, 'Excel');
    await tapText(tester, 'Add');
    expect(find.widgetWithText(InputChip, 'Excel'), findsOneWidget);

    await tapText(tester, 'Write my CV');

    expect(api.sent!.experiences.first.company, 'Acme');
    expect(api.sent!.skills, ['Excel']);
    expect(find.text('Your CV is ready'), findsOneWidget);
    expect(find.text('A careful accountant.'), findsOneWidget);

    await tapText(tester, 'Save to my profile');

    expect(find.text('Your CV is saved to your profile.'), findsOneWidget);
  });

  testWidgets('shows the writer\'s questions and then the CV', (tester) async {
    api.questions = ['What did you achieve at Acme?'];
    await open(tester);

    await tapText(tester, 'Next');
    await tester.enterText(find.widgetWithText(TextFormField, 'Employer'), 'Acme');
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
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
    await tester.enterText(find.widgetWithText(TextFormField, 'Employer'), 'Acme');
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Write my CV');
    await tapText(tester, 'Save to my profile');

    expect(find.textContaining('saved as a draft'), findsOneWidget);
    expect(find.text('Choose a plan'), findsOneWidget);
  });

  testWidgets('is in Swahili', (tester) async {
    await open(tester, locale: const Locale('sw'));

    expect(find.text('Nitengenezee CV'), findsOneWidget);
    expect(find.text('Kuhusu wewe'), findsOneWidget);
    expect(find.text('Endelea'), findsOneWidget);
  });
}
