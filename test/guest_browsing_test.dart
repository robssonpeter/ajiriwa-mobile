import 'package:ajiriwa/core/navigation/guest_access.dart';
import 'package:ajiriwa/core/widgets/sign_in_required.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

void main() {
  group('isGuestBrowsable', () {
    test('the jobs list and a job\'s details are open to everyone', () {
      expect(isGuestBrowsable('/jobs'), isTrue);
      expect(isGuestBrowsable('/jobs?query=driver'), isTrue);
      expect(isGuestBrowsable('/job/entry-level-full-stack-developer-6b22'), isTrue);
      expect(isGuestBrowsable('/job/some-job?apply=1'), isTrue);
    });

    test('everything that belongs to an account is not', () {
      for (final path in [
        '/dashboard',
        '/applications',
        '/application/12',
        '/saved-jobs',
        '/profile',
        '/resume/view',
        '/resume/edit',
        '/notifications',
        '/auto-apply',
        '/job-alerts',
        '/subscription',
        '/onboarding',
        '/',
      ]) {
        expect(isGuestBrowsable(path), isFalse, reason: path);
      }
    });
  });

  group('sign-in prompt', () {
    Future<void> open(WidgetTester tester, Locale locale) async {
      await tester.pumpWidget(localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(onPressed: () => showSignInRequired(context), child: const Text('go')),
          ),
        ),
        locale: locale,
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('offers to sign in or create an account', (tester) async {
      await open(tester, const Locale('en'));

      expect(find.text('Sign in to continue'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
    });

    testWidgets('is in Swahili in Swahili', (tester) async {
      await open(tester, const Locale('sw'));

      expect(find.text('Ingia ili uendelee'), findsOneWidget);
      expect(find.text('Ingia'), findsOneWidget);
      expect(find.text('Fungua akaunti'), findsOneWidget);
    });

    testWidgets('Not now closes it', (tester) async {
      await open(tester, const Locale('en'));

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to continue'), findsNothing);
    });
  });

  testWidgets('the guest bar offers both ways in', (tester) async {
    await tester.pumpWidget(localizedApp(const Scaffold(bottomNavigationBar: GuestBar()), locale: const Locale('sw')));

    expect(find.text('Ingia'), findsOneWidget);
    expect(find.text('Fungua akaunti'), findsOneWidget);
  });
}
