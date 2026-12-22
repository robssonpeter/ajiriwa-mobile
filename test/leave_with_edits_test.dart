import 'package:ajiriwa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_event.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/auth_state.dart';
import 'package:ajiriwa/features/profile/presentation/screens/change_password_screen.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';
import 'package:go_router/go_router.dart';

class _FakeAuth extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuth() : super(AuthInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _open(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(path: '/profile', name: 'profile', builder: (_, __) => const Scaffold(body: Text('PROFILE'))),
      GoRoute(
        path: '/change',
        builder: (_, __) => BlocProvider<AuthBloc>.value(value: _FakeAuth(), child: const ChangePasswordScreen()),
      ),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    locale: const Locale('en'),
    localizationsDelegates: testLocalizationsDelegates,
    supportedLocales: testSupportedLocales,
  ));
  router.push('/change');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('change password: leaves silently when nothing was typed', (tester) async {
    await _open(tester);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('PROFILE'), findsOneWidget);
  });

  testWidgets('change password: asks before throwing away typed passwords', (tester) async {
    await _open(tester);
    await tester.enterText(find.byType(TextFormField).first, 'secret');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsNothing);
    expect(find.byType(ChangePasswordScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsOneWidget);
  });
}
