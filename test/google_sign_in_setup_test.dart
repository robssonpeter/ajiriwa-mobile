import 'package:ajiriwa/features/auth/data/google_sign_in_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(GoogleSignInSetup.resetForTest);

  test('initialises once, with the server client id, however many times it is asked', () async {
    final seen = <String>[];
    Future<void> init(String id) async => seen.add(id);

    await GoogleSignInSetup.ensureInitialized(initializer: init);
    await GoogleSignInSetup.ensureInitialized(initializer: init);
    await Future.wait([
      GoogleSignInSetup.ensureInitialized(initializer: init),
      GoogleSignInSetup.ensureInitialized(initializer: init),
    ]);

    expect(seen, [GoogleSignInSetup.serverClientId]);
    expect(GoogleSignInSetup.serverClientId, endsWith('.apps.googleusercontent.com'));
  });

  test('taps made while the first initialisation is still running share it', () async {
    var calls = 0;
    Future<void> slow(String id) async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    await Future.wait([
      GoogleSignInSetup.ensureInitialized(initializer: slow),
      GoogleSignInSetup.ensureInitialized(initializer: slow),
      GoogleSignInSetup.ensureInitialized(initializer: slow),
    ]);

    expect(calls, 1);
  });

  test('a failed initialisation is retried on the next tap, not remembered', () async {
    var attempts = 0;
    Future<void> flaky(String id) async {
      attempts++;
      if (attempts == 1) throw StateError('offline');
    }

    await expectLater(GoogleSignInSetup.ensureInitialized(initializer: flaky), throwsStateError);
    await GoogleSignInSetup.ensureInitialized(initializer: flaky);

    expect(attempts, 2);
  });
}
