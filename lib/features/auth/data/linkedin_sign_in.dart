import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// The app's half of "Continue with LinkedIn": the website's LinkedIn login runs in the system
/// browser and comes back to the app with a link (`net.ajiriwa.app://auth?code=...`).
///
/// Another app can register the same link scheme and read that link, so the code in it is useless
/// without a secret only this app holds (PKCE): the app keeps a random *verifier*, sends the server
/// only its SHA-256 *challenge* when it starts, and shows the verifier only when it swaps the code.
class LinkedInSignIn {
  LinkedInSignIn._();

  static const String callbackScheme = 'net.ajiriwa.app';

  /// Where the browser leg starts (the website, not the API).
  static const String _start = 'https://www.ajiriwa.net/auth/mobile/linkedin';

  /// A fresh random verifier: 32 random bytes as 43 URL-safe characters.
  static String newVerifier([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// base64url(SHA-256(verifier)), what the server stores and later compares.
  static String challengeFor(String verifier) =>
      base64Url.encode(sha256.convert(utf8.encode(verifier)).bytes).replaceAll('=', '');

  static Uri startUri(String verifier) =>
      Uri.parse(_start).replace(queryParameters: {'challenge': challengeFor(verifier)});

  /// What came back in the link.
  static LinkedInResult parseCallback(Uri uri) {
    final error = uri.queryParameters['error'];
    final code = uri.queryParameters['code'];
    if (code != null && code.isNotEmpty && error == null) return LinkedInResult.code(code);
    return switch (error) {
      'cancelled' => const LinkedInResult.failed(LinkedInFailure.cancelled),
      'candidates_only' => const LinkedInResult.failed(LinkedInFailure.candidatesOnly),
      _ => const LinkedInResult.failed(LinkedInFailure.failed),
    };
  }
}

enum LinkedInFailure { cancelled, candidatesOnly, failed }

class LinkedInResult {
  final String? code;
  final LinkedInFailure? failure;

  const LinkedInResult.code(String this.code) : failure = null;
  const LinkedInResult.failed(LinkedInFailure this.failure) : code = null;

  bool get ok => code != null;
}
