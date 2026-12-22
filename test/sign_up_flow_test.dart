import 'package:ajiriwa/features/auth/domain/repositories/auth_repository.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/bloc.dart';
import 'package:ajiriwa/features/auth/presentation/screens/register_screen.dart';
import 'package:ajiriwa/features/onboarding/presentation/screens/cv_choice_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

// Layout is not asserted here: the test font makes every glyph one em wide, so rows that fit in
// the real font report false overflows. Check layout on a device.

/// A repository that is never called: the screens under test only render, they do not submit.
class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: testLocalizationsDelegates,
      supportedLocales: testSupportedLocales,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF10B981)),
      home: BlocProvider<AuthBloc>.value(
        value: AuthBloc(authRepository: _UnusedAuthRepository()),
        child: child,
      ),
    );

void main() {
  testWidgets('sign-up moves from the basics to the password step', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const RegisterScreen()));
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Peter Mgembe');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'peter@example.com');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nice to meet you, Peter'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('first step will not continue without a valid email', (tester) async {
    await tester.pumpWidget(_host(const RegisterScreen()));
    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Peter');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'not-an-email');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Create account'), findsNothing);
  });

  testWidgets('CV choice shows both options and the skip link', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const CvChoiceScreen()));
    expect(find.text('Upload my CV'), findsOneWidget);
    expect(find.text("I'll fill it in myself"), findsOneWidget);
    expect(find.text("I'll do this later"), findsOneWidget);
  });
}
