import 'package:google_sign_in/google_sign_in.dart';

/// Sets Google Sign-In up once. google_sign_in 7.x refuses to sign anyone in until `initialize` has
/// been called, and it needs the project's **web** OAuth client id as `serverClientId`: that is the
/// audience of the ID token the server checks (it must equal the server's GOOGLE_CLIENT_ID, or be
/// listed in its GOOGLE_MOBILE_CLIENT_IDS).
class GoogleSignInSetup {
  GoogleSignInSetup._();

  /// The web client of the ajiriwa-push-notifications project (the type-3 client in
  /// google-services.json). `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` overrides it for other builds.
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '117362381735-evf4vv30ll8spgm0dc7mcft59atk31n3.apps.googleusercontent.com',
  );

  static Future<void>? _ready;

  /// Initialises Google Sign-In the first time it is called; later calls (and calls made while the
  /// first is still running) share that one initialisation. A failed attempt is not remembered, so the
  /// next tap tries again.
  static Future<void> ensureInitialized({Future<void> Function(String serverClientId)? initializer}) {
    final run = initializer ?? (id) => GoogleSignIn.instance.initialize(serverClientId: id);
    return _ready ??= run(serverClientId).catchError((Object e) {
      _ready = null;
      throw e;
    });
  }

  static void resetForTest() => _ready = null;
}
