import 'package:ajiriwa/core/navigation/app_router.dart';
import 'package:ajiriwa/features/auth/domain/entities/user.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_event.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_state.dart';
import 'package:ajiriwa/features/cv_assistant/presentation/start_cv_assistant.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/localized_app.dart';

class _FakeAuth extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuth(int completion)
      : super(Authenticated(User(id: 1, name: 'A B', email: 'a@b.c', token: 't', candidateDetails: {'profile_completion': completion})));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _open(WidgetTester tester, int completion) async {
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => BlocProvider<AuthBloc>.value(
        value: _FakeAuth(completion),
        child: Builder(
          builder: (context) => Scaffold(body: ElevatedButton(onPressed: () => startCvAssistant(context), child: const Text('start'))),
        ),
      ),
    ),
    GoRoute(path: AppRouter.onboardingAssistantPath, builder: (_, __) => const Scaffold(body: Text('ASSISTANT'))),
  ]);
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: testLocalizationsDelegates,
    supportedLocales: testSupportedLocales,
    locale: const Locale('en'),
  ));
  await tester.tap(find.text('start'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a profile with content asks before the assistant replaces it', (tester) async {
    await _open(tester, 60);

    expect(find.text('Replace what is in your profile?'), findsOneWidget);
    expect(find.textContaining('replace the work, education, skills and languages'), findsOneWidget);
    expect(find.text('ASSISTANT'), findsNothing);
  });

  testWidgets('cancelling leaves the profile alone', (tester) async {
    await _open(tester, 60);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('ASSISTANT'), findsNothing);
    expect(find.text('Replace what is in your profile?'), findsNothing);
  });

  testWidgets('continuing opens the assistant', (tester) async {
    await _open(tester, 60);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('ASSISTANT'), findsOneWidget);
  });

  testWidgets('a profile still at its sign-up default has nothing to lose, so no question', (tester) async {
    await _open(tester, 10);

    expect(find.text('ASSISTANT'), findsOneWidget);
  });
}
